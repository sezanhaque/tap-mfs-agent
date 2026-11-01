package com.trustandpay.agentapp.printer

import android.Manifest
import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.ActivityNotFoundException
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.location.LocationManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.IntentCompat
import androidx.core.location.LocationManagerCompat
import com.trustandpay.agentapp.pigeon.PrinterAvailabilityDto
import com.trustandpay.agentapp.pigeon.PrinterConnectionStateDto
import com.trustandpay.agentapp.pigeon.PrinterDeviceDto
import com.trustandpay.agentapp.pigeon.PrinterFlutterApi
import com.trustandpay.agentapp.pigeon.PrinterFlutterError
import com.trustandpay.agentapp.pigeon.PrinterHostApi
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry
import java.io.IOException
import java.io.OutputStream
import java.util.UUID
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Bluetooth Classic (RFCOMM / SPP) transport for thermal receipt printers, behind the generated
 * [PrinterHostApi] (`pigeons/printer_api.dart`).
 *
 * Transport only: permissions, adapter state, discovery, bonding, connect, chunked write,
 * disconnect. It never sees ESC/POS — Dart hands over one opaque byte array per job and this
 * class paces it out in [chunkSize] pieces on a single background thread, reporting progress
 * through [PrinterFlutterApi] on the main thread.
 *
 * Known pitfalls of the plugin it replaces, avoided here: no byte-by-byte array rebuilding, no
 * blocking I/O on the main thread, every pending callback is settled (a permission that is
 * missing answers at once instead of hanging), the failed socket is closed, and the insecure
 * RFCOMM socket is tried when the secure one is refused.
 *
 * @author Sayedul Haque Sarker Sezan, email: sezansarker@gmail.com
 */
class BluetoothPrinterService :
    FlutterPlugin,
    ActivityAware,
    PrinterHostApi,
    PluginRegistry.RequestPermissionsResultListener,
    PluginRegistry.ActivityResultListener {

    companion object {
        private val TAG = BluetoothPrinterService::class.java.simpleName

        /** Serial Port Profile — what every ESC/POS Bluetooth printer speaks. */
        private val SPP_UUID: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")

        /** Request codes. SmsConsentService owns 10020/10021, BluetoothRadioService 10030. */
        private const val REQUEST_PERMISSIONS = 10040
        private const val REQUEST_ENABLE_BLUETOOTH = 10041

        private const val BOND_TIMEOUT_MS = 30_000L

        // Stable error codes, decoded by Dart's `PrinterFailure.fromCode`.
        private const val E_UNSUPPORTED = "unsupported"
        private const val E_PERMISSION = "permission-denied"
        private const val E_BLUETOOTH_OFF = "bluetooth-off"
        private const val E_NOT_FOUND = "not-found"
        private const val E_PAIR_FAILED = "pair-failed"
        private const val E_CONNECT_TIMEOUT = "connect-timeout"
        private const val E_CONNECT_FAILED = "connect-failed"
        private const val E_NOT_CONNECTED = "not-connected"
        private const val E_DISCONNECTED = "disconnected"
        private const val E_WRITE_FAILED = "write-failed"
        private const val E_BUSY = "busy"
        private const val E_CANCELLED = "cancelled"
    }

    private var context: Context? = null
    private var activity: Activity? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var flutterApi: PrinterFlutterApi? = null

    private val mainHandler = Handler(Looper.getMainLooper())

    /** All socket I/O. One thread, so connect / write / disconnect never interleave. */
    private val io: ExecutorService = Executors.newSingleThreadExecutor()

    // Deviation from Merchant: socket and connecting are @Volatile because cancelWrite() and
    // disconnect() close them from the calling thread (see abortIo).
    @Volatile private var socket: BluetoothSocket? = null
    @Volatile private var connecting: BluetoothSocket? = null
    private var output: OutputStream? = null
    private val cancelWriteFlag = AtomicBoolean(false)
    // Deviation from Merchant: set when a cancel closed (or will close) the socket being connected.
    private val connectCancelled = AtomicBoolean(false)
    private val writing = AtomicBoolean(false)
    private val chunkedWriter = ChunkedWriter()

    private var pendingPermissions: ((Result<PrinterAvailabilityDto>) -> Unit)? = null
    private var pendingEnable: ((Result<Boolean>) -> Unit)? = null
    // Deviation from Merchant: one pair() call at a time; a new one cancels the stale bond's call.
    private val pendingPair = PendingCallback<Unit>()

    /** True after the user refused with "Don't ask again" during this process. */
    private var permissionPermanentlyDenied = false

    private var discoveryReceiver: BroadcastReceiver? = null
    private var discoveryTimeout: Runnable? = null
    private var bondReceiver: BroadcastReceiver? = null
    private var bondTimeout: Runnable? = null
    private var adapterReceiver: BroadcastReceiver? = null

    private val adapter: BluetoothAdapter?
        get() = (context?.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter

    // ---------------------------------------------------------------------------------
    // Plugin lifecycle
    // ---------------------------------------------------------------------------------

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        PrinterHostApi.setUp(binding.binaryMessenger, this)
        flutterApi = PrinterFlutterApi(binding.binaryMessenger)
        registerAdapterReceiver()
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        PrinterHostApi.setUp(binding.binaryMessenger, null)
        stopDiscovery()
        // Deviation from Merchant: the in-flight pair() call is answered, not dropped.
        finishPair(Result.failure(error(E_CANCELLED, "Engine detached")))
        unregisterAdapterReceiver()
        // Deviation from Merchant: close now so a blocked write/connect ends instead of holding
        // the io thread (and the queued cleanup behind it).
        abortIo()
        // Deviation from Merchant: a second detach (executor already shut down) closes directly.
        io.executeOr(onRejected = { closeSocket() }) { closeSocket() }
        // One plugin per engine: the thread goes with it.
        io.shutdown()
        flutterApi = null
        context = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) = attach(binding)

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = attach(binding)

    override fun onDetachedFromActivityForConfigChanges() = detach()

    override fun onDetachedFromActivity() {
        detach()
        // Nothing can answer a dialog without an activity.
        pendingPermissions?.invoke(Result.failure(error(E_CANCELLED, "Activity detached")))
        pendingPermissions = null
        pendingEnable?.invoke(Result.success(false))
        pendingEnable = null
    }

    private fun attach(binding: ActivityPluginBinding) {
        activity = binding.activity
        activityBinding = binding
        binding.addRequestPermissionsResultListener(this)
        binding.addActivityResultListener(this)
    }

    private fun detach() {
        activityBinding?.removeRequestPermissionsResultListener(this)
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
        activity = null
    }

    // ---------------------------------------------------------------------------------
    // Permissions and adapter state
    // ---------------------------------------------------------------------------------

    /** What this API level needs at runtime to list, find and talk to a printer. */
    private fun requiredPermissions(): Array<String> =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            arrayOf(Manifest.permission.BLUETOOTH_CONNECT, Manifest.permission.BLUETOOTH_SCAN)
        } else {
            // Classic discovery on Android 11 and below is gated on location.
            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }

    private fun hasPermissions(): Boolean {
        val ctx = context ?: return false
        return requiredPermissions().all {
            ContextCompat.checkSelfPermission(ctx, it) == PackageManager.PERMISSION_GRANTED
        }
    }

    private fun locationServicesOn(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) return true
        val lm = context?.getSystemService(Context.LOCATION_SERVICE) as? LocationManager ?: return true
        return LocationManagerCompat.isLocationEnabled(lm)
    }

    private fun availability(): PrinterAvailabilityDto {
        val bt = adapter ?: return PrinterAvailabilityDto.UNSUPPORTED
        if (!hasPermissions()) {
            return if (permissionPermanentlyDenied) PrinterAvailabilityDto.PERMISSION_PERMANENTLY_DENIED
            else PrinterAvailabilityDto.PERMISSION_REQUIRED
        }
        if (!locationServicesOn()) return PrinterAvailabilityDto.LOCATION_SERVICES_OFF
        if (!bt.isOn()) return PrinterAvailabilityDto.BLUETOOTH_OFF
        return PrinterAvailabilityDto.READY
    }

    override fun getAvailability(callback: (Result<PrinterAvailabilityDto>) -> Unit) {
        callback(Result.success(availability()))
    }

    override fun requestPermissions(callback: (Result<PrinterAvailabilityDto>) -> Unit) {
        if (hasPermissions()) {
            callback(Result.success(availability()))
            return
        }
        val act = activity
        if (act == null) {
            callback(Result.success(PrinterAvailabilityDto.PERMISSION_REQUIRED))
            return
        }
        // Only one dialog at a time; a second caller gets the first one's answer.
        pendingPermissions?.invoke(Result.failure(error(E_BUSY, "Permission request in flight")))
        pendingPermissions = callback
        ActivityCompat.requestPermissions(act, requiredPermissions(), REQUEST_PERMISSIONS)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != REQUEST_PERMISSIONS) return false
        val callback = pendingPermissions ?: return true
        pendingPermissions = null

        val denied = permissions.indices.filter {
            grantResults.getOrNull(it) != PackageManager.PERMISSION_GRANTED
        }
        if (denied.isEmpty()) {
            callback(Result.success(availability()))
            return true
        }
        val act = activity
        // Denied, and the system will not show the dialog again: only Settings can fix it.
        permissionPermanentlyDenied = act != null && denied.any {
            !ActivityCompat.shouldShowRequestPermissionRationale(act, permissions[it])
        }
        callback(
            Result.success(
                if (permissionPermanentlyDenied) PrinterAvailabilityDto.PERMISSION_PERMANENTLY_DENIED
                else PrinterAvailabilityDto.PERMISSION_REQUIRED,
            ),
        )
        return true
    }

    override fun requestEnableBluetooth(callback: (Result<Boolean>) -> Unit) {
        val bt = adapter
        if (bt == null) {
            callback(Result.success(false))
            return
        }
        if (bt.isOn()) {
            callback(Result.success(true))
            return
        }
        val act = activity
        if (act == null || !hasPermissions()) {
            callback(Result.success(false))
            return
        }
        pendingEnable?.invoke(Result.success(false))
        pendingEnable = callback
        try {
            act.startActivityForResult(Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE), REQUEST_ENABLE_BLUETOOTH)
        } catch (e: Exception) {
            Log.w(TAG, "Enable-Bluetooth dialog could not be raised", e)
            pendingEnable = null
            callback(Result.success(false))
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_ENABLE_BLUETOOTH) return false
        val callback = pendingEnable ?: return true
        pendingEnable = null
        // The adapter, not resultCode: several OEM builds (and Android 13+) answer
        // RESULT_CANCELED even after the user allowed.
        callback(Result.success(adapter?.isOn() == true))
        return true
    }

    override fun openAppSettings() {
        val ctx = activity ?: context ?: return
        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
            .setData(Uri.fromParts("package", ctx.packageName, null))
        if (ctx !is Activity) intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try {
            ctx.startActivity(intent)
        } catch (e: ActivityNotFoundException) {
            Log.w(TAG, "App settings not available", e)
        }
    }

    override fun openBluetoothSettings() {
        val ctx = activity ?: context ?: return
        for (action in listOf(Settings.ACTION_BLUETOOTH_SETTINGS, Settings.ACTION_SETTINGS)) {
            val intent = Intent(action)
            if (ctx !is Activity) intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            try {
                ctx.startActivity(intent)
                return
            } catch (_: ActivityNotFoundException) {
                // Try the next one.
            }
        }
    }

    private fun registerAdapterReceiver() {
        val ctx = context ?: return
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(c: Context?, intent: Intent?) {
                if (intent?.action != BluetoothAdapter.ACTION_STATE_CHANGED) return
                val state = intent.getIntExtra(BluetoothAdapter.EXTRA_STATE, BluetoothAdapter.ERROR)
                when (state) {
                    BluetoothAdapter.STATE_ON -> onMain { flutterApi?.onAdapterStateChanged(true) {} }
                    BluetoothAdapter.STATE_OFF, BluetoothAdapter.STATE_TURNING_OFF -> {
                        stopDiscovery()
                        // Deviation from Merchant: after engine detach the executor is gone; close here.
                        io.executeOr(onRejected = { closeSocket() }) { closeSocket() }
                        onMain { flutterApi?.onAdapterStateChanged(false) {} }
                    }
                }
            }
        }
        ContextCompat.registerReceiver(
            ctx,
            receiver,
            IntentFilter(BluetoothAdapter.ACTION_STATE_CHANGED),
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        adapterReceiver = receiver
    }

    private fun unregisterAdapterReceiver() {
        val receiver = adapterReceiver ?: return
        adapterReceiver = null
        try {
            context?.unregisterReceiver(receiver)
        } catch (_: IllegalArgumentException) {
        }
    }

    // ---------------------------------------------------------------------------------
    // Devices
    // ---------------------------------------------------------------------------------

    private fun dto(device: BluetoothDevice, rssi: Int? = null): PrinterDeviceDto {
        // Deviation from Merchant: Exception, not only SecurityException; this runs in a receiver.
        val name = try {
            device.name
        } catch (_: Exception) {
            null
        }
        val bonded = try {
            device.bondState == BluetoothDevice.BOND_BONDED
        } catch (_: Exception) {
            false
        }
        return PrinterDeviceDto(id = device.address, name = name, bonded = bonded, rssi = rssi?.toLong())
    }

    override fun getBondedDevices(callback: (Result<List<PrinterDeviceDto>>) -> Unit) {
        val bt = adapter
        if (bt == null) {
            callback(Result.failure(error(E_UNSUPPORTED, "No Bluetooth adapter")))
            return
        }
        if (!hasPermissions()) {
            callback(Result.failure(error(E_PERMISSION, "Bluetooth permission missing")))
            return
        }
        // Deviation from Merchant: a stack failure (null or a throw) lists nothing so the picker and
        // discovery still run; "bluetooth-off" here would loop the user on a radio that is on.
        // The reply is sent outside the try so it is sent once.
        val result = try {
            val bonded = bt.bondedDevices
            if (bonded == null) Log.w(TAG, "Bonded devices unavailable: null")
            Result.success(bonded.orEmpty().map { dto(it) })
        } catch (e: SecurityException) {
            Result.failure(error(E_PERMISSION, e.message))
        } catch (e: Exception) {
            Log.w(TAG, "Bonded devices unavailable: ${e.javaClass.simpleName}")
            Result.success(emptyList())
        }
        callback(result)
    }

    override fun startDiscovery(timeoutMs: Long, callback: (Result<Unit>) -> Unit) {
        val bt = adapter
        val ctx = context
        if (bt == null || ctx == null) {
            callback(Result.failure(error(E_UNSUPPORTED, "No Bluetooth adapter")))
            return
        }
        if (!hasPermissions()) {
            callback(Result.failure(error(E_PERMISSION, "Bluetooth permission missing")))
            return
        }
        if (!bt.isOn()) {
            callback(Result.failure(error(E_BLUETOOTH_OFF, "Bluetooth is off")))
            return
        }
        stopDiscovery()

        val receiver = object : BroadcastReceiver() {
            override fun onReceive(c: Context?, intent: Intent?) {
                when (intent?.action) {
                    BluetoothDevice.ACTION_FOUND -> {
                        val device = deviceOf(intent)
                        val rssi = intent.getShortExtra(BluetoothDevice.EXTRA_RSSI, Short.MIN_VALUE).toInt()
                        if (device != null) {
                            val found = dto(device, if (rssi == Short.MIN_VALUE.toInt()) null else rssi)
                            onMain { flutterApi?.onDeviceFound(found) {} }
                        }
                    }
                    BluetoothAdapter.ACTION_DISCOVERY_FINISHED -> finishDiscovery()
                }
            }
        }
        val filter = IntentFilter().apply {
            addAction(BluetoothDevice.ACTION_FOUND)
            addAction(BluetoothAdapter.ACTION_DISCOVERY_FINISHED)
        }
        // System broadcasts reach a non-exported receiver; nothing else may feed it.
        ContextCompat.registerReceiver(ctx, receiver, filter, ContextCompat.RECEIVER_NOT_EXPORTED)
        discoveryReceiver = receiver

        val started = try {
            bt.startDiscovery()
        } catch (e: SecurityException) {
            finishDiscovery()
            callback(Result.failure(error(E_PERMISSION, e.message)))
            return
        } catch (e: Exception) {
            // Deviation from Merchant: an unchecked stack error is "could not start", not a crash.
            Log.w(TAG, "startDiscovery threw", e)
            false
        }
        if (!started) {
            finishDiscovery()
            callback(Result.failure(error(E_BUSY, "Discovery could not start")))
            return
        }
        val timeout = Runnable { stopDiscovery() }
        discoveryTimeout = timeout
        mainHandler.postDelayed(timeout, timeoutMs.coerceIn(1_000L, 60_000L))
        callback(Result.success(Unit))
    }

    override fun stopDiscovery() {
        if (discoveryReceiver == null) return
        // Deviation from Merchant: Exception; also reached from the adapter receiver and detach.
        try {
            adapter?.cancelDiscovery()
        } catch (_: Exception) {
        }
        finishDiscovery()
    }

    /** Unregisters and tells Dart once, whatever ended the scan. */
    private fun finishDiscovery() {
        discoveryTimeout?.let { mainHandler.removeCallbacks(it) }
        discoveryTimeout = null
        val receiver = discoveryReceiver ?: return
        discoveryReceiver = null
        try {
            context?.unregisterReceiver(receiver)
        } catch (_: IllegalArgumentException) {
        }
        onMain { flutterApi?.onDiscoveryFinished {} }
    }

    override fun pair(deviceId: String, callback: (Result<Unit>) -> Unit) {
        // Deviation from Merchant: Merchant dropped a stale bond's receiver with its call unanswered.
        // The stale call is answered "cancelled" once, its receiver and timeout go, and this call
        // becomes the pending one; every reply below goes through finishPair (exactly once).
        unregisterBondReceiver()
        pendingPair.replace(Result.failure(error(E_CANCELLED, "Superseded by a new pairing")), callback)
        val bt = adapter
        val ctx = context
        if (bt == null || ctx == null) {
            finishPair(Result.failure(error(E_UNSUPPORTED, "No Bluetooth adapter")))
            return
        }
        val device = remoteDevice(bt, deviceId) ?: run {
            finishPair(Result.failure(error(E_NOT_FOUND, "Unknown device $deviceId")))
            return
        }
        try {
            if (device.bondState == BluetoothDevice.BOND_BONDED) {
                finishPair(Result.success(Unit))
                return
            }
            val receiver = object : BroadcastReceiver() {
                override fun onReceive(c: Context?, intent: Intent?) {
                    // Deviation from Merchant: a broadcast already queued after unregister must not reply twice.
                    if (bondReceiver !== this) return
                    if (intent?.action != BluetoothDevice.ACTION_BOND_STATE_CHANGED) return
                    val changed = deviceOf(intent)
                    if (changed?.address != device.address) return
                    when (intent.getIntExtra(BluetoothDevice.EXTRA_BOND_STATE, BluetoothDevice.BOND_NONE)) {
                        BluetoothDevice.BOND_BONDED -> finishPair(Result.success(Unit))
                        // Rejected, wrong PIN, or timed out on the printer side.
                        BluetoothDevice.BOND_NONE -> finishPair(Result.failure(error(E_PAIR_FAILED, "Bonding failed")))
                    }
                }
            }
            ContextCompat.registerReceiver(
                ctx,
                receiver,
                IntentFilter(BluetoothDevice.ACTION_BOND_STATE_CHANGED),
                ContextCompat.RECEIVER_NOT_EXPORTED,
            )
            bondReceiver = receiver
            val timeout = Runnable {
                if (bondReceiver === receiver) {
                    finishPair(Result.failure(error(E_PAIR_FAILED, "Bonding timed out")))
                }
            }
            bondTimeout = timeout
            mainHandler.postDelayed(timeout, BOND_TIMEOUT_MS)

            // Discovery slows bonding to a crawl.
            try {
                bt.cancelDiscovery()
            } catch (_: Exception) {
            }
            // Deviation from Merchant: a bond left BONDING by a cancelled pairing is re-picked here;
            // createBond() would refuse, so wait for the receiver/timeout above. State is read after
            // the receiver is registered, so a bond finishing meanwhile is not missed.
            when (bondActionFor(device.bondState)) {
                BondAction.WAIT -> Unit
                BondAction.DONE -> finishPair(Result.success(Unit))
                BondAction.CREATE ->
                    if (!device.createBond()) {
                        finishPair(Result.failure(error(E_PAIR_FAILED, "createBond refused")))
                    }
            }
        } catch (e: SecurityException) {
            finishPair(Result.failure(error(E_PERMISSION, e.message)))
        } catch (e: Exception) {
            // Deviation from Merchant: bondState/createBond can throw unchecked on some stacks;
            // finishPair is a no-op if this call was already answered.
            finishPair(Result.failure(error(E_PAIR_FAILED, e.message)))
        }
    }

    /** Deviation from Merchant: the one way pair() answers; drops the bond receiver and timeout first. */
    private fun finishPair(result: Result<Unit>) {
        unregisterBondReceiver()
        pendingPair.settle(result)
    }

    private fun unregisterBondReceiver() {
        bondTimeout?.let { mainHandler.removeCallbacks(it) }
        bondTimeout = null
        val receiver = bondReceiver ?: return
        bondReceiver = null
        try {
            context?.unregisterReceiver(receiver)
        } catch (_: IllegalArgumentException) {
        }
    }

    private fun remoteDevice(bt: BluetoothAdapter, id: String): BluetoothDevice? =
        try {
            if (BluetoothAdapter.checkBluetoothAddress(id)) bt.getRemoteDevice(id) else null
        } catch (_: Exception) {
            // Deviation from Merchant: Exception, not only IllegalArgumentException; main thread.
            null
        }

    /**
     * Deviation from Merchant: IntentCompat works around the Android 13 bug in the typed
     * getParcelableExtra (it falls back to the untyped getter there); the try is a last resort.
     */
    private fun deviceOf(intent: Intent): BluetoothDevice? =
        try {
            IntentCompat.getParcelableExtra(intent, BluetoothDevice.EXTRA_DEVICE, BluetoothDevice::class.java)
        } catch (_: Exception) {
            null
        }

    // ---------------------------------------------------------------------------------
    // Connection and transfer (io thread)
    // ---------------------------------------------------------------------------------

    override fun connect(deviceId: String, timeoutMs: Long, callback: (Result<Unit>) -> Unit) {
        val bt = adapter
        if (bt == null) {
            callback(Result.failure(error(E_UNSUPPORTED, "No Bluetooth adapter")))
            return
        }
        if (!hasPermissions()) {
            callback(Result.failure(error(E_PERMISSION, "Bluetooth permission missing")))
            return
        }
        if (!bt.isOn()) {
            callback(Result.failure(error(E_BLUETOOTH_OFF, "Bluetooth is off")))
            return
        }
        val device = remoteDevice(bt, deviceId) ?: run {
            callback(Result.failure(error(E_NOT_FOUND, "Unknown device $deviceId")))
            return
        }
        if (writing.get()) {
            callback(Result.failure(error(E_BUSY, "A write is in progress")))
            return
        }

        // Deviation from Merchant: a cancel from here on aborts this connect with E_CANCELLED.
        connectCancelled.set(false)
        onMain { flutterApi?.onConnectionStateChanged(PrinterConnectionStateDto.CONNECTING, null) {} }
        // Deviation from Merchant: a shut-down executor answers once instead of throwing on main.
        io.executeOr(onRejected = {
            onMain {
                flutterApi?.onConnectionStateChanged(PrinterConnectionStateDto.FAILED, E_CONNECT_FAILED) {}
                callback(Result.failure(error(E_CONNECT_FAILED, "Transport shut down")))
            }
        }) {
            closeSocket()
            // Deviation from Merchant: Exception; an uncaught throw on io kills the process.
            try {
                bt.cancelDiscovery()
            } catch (_: Exception) {
            }

            val result = try {
                openSocket(device, timeoutMs)
            } catch (e: SecurityException) {
                Result.failure(error(E_PERMISSION, e.message))
            } catch (e: Exception) {
                // Deviation from Merchant: anything unchecked still answers the pigeon call once.
                Result.failure(error(E_CONNECT_FAILED, e.message))
            }.mapCatching { opened ->
                socket = opened
                output = opened.outputStream
                // Deviation from Merchant: re-check after publishing socket; abortIo sets the flag
                // before reading socket, so either it closed this socket or we see the flag here.
                if (connectCancelled.get()) {
                    closeSocket()
                    throw error(E_CANCELLED, "Connect cancelled")
                }
                opened
            }
            result.fold(
                onSuccess = {
                    onMain {
                        flutterApi?.onConnectionStateChanged(PrinterConnectionStateDto.CONNECTED, null) {}
                        callback(Result.success(Unit))
                    }
                },
                onFailure = { failure ->
                    // Deviation from Merchant: only mapCatching above can yield a non-pigeon error
                    // (e.g. outputStream threw); drop the half-published socket, reply with a code.
                    val err = failure as? PrinterFlutterError
                        ?: error(E_CONNECT_FAILED, failure.message).also { closeSocket() }
                    onMain {
                        flutterApi?.onConnectionStateChanged(PrinterConnectionStateDto.FAILED, err.code) {}
                        callback(Result.failure(err))
                    }
                },
            )
        }
    }

    /**
     * Opens the SPP socket, secure first and insecure as a fallback, with a watchdog that closes
     * a socket still connecting after [timeoutMs] so `connect()` returns instead of hanging on
     * the OS default. Runs on the io thread.
     */
    private fun openSocket(device: BluetoothDevice, timeoutMs: Long): Result<BluetoothSocket> {
        var lastError: Exception? = null
        val attempts = listOf<() -> BluetoothSocket>(
            { device.createRfcommSocketToServiceRecord(SPP_UUID) },
            { device.createInsecureRfcommSocketToServiceRecord(SPP_UUID) },
        )
        for (open in attempts) {
            val candidate = try {
                open()
            } catch (e: IOException) {
                lastError = e
                continue
            }
            // Deviation from Merchant: publish the socket so a cancel can close it, then check the
            // flag (volatile both ways: either the cancel sees the socket or we see the flag).
            connecting = candidate
            if (connectCancelled.get()) {
                connecting = null
                closeQuietly(candidate)
                return Result.failure(error(E_CANCELLED, "Connect cancelled"))
            }
            val timedOut = AtomicBoolean(false)
            val watchdog = Runnable {
                timedOut.set(true)
                // Deviation from Merchant: main thread; any throw from close() would crash the app.
                closeQuietly(candidate)
            }
            mainHandler.postDelayed(watchdog, timeoutMs.coerceIn(1_000L, 60_000L))
            try {
                candidate.connect()
                mainHandler.removeCallbacks(watchdog)
                connecting = null
                return Result.success(candidate)
            } catch (e: Exception) {
                // Deviation from Merchant: Exception, not only IOException, so an unchecked throw
                // (e.g. SecurityException) still removes the watchdog and closes the candidate.
                mainHandler.removeCallbacks(watchdog)
                connecting = null
                closeQuietly(candidate)
                // Deviation from Merchant: a socket closed by cancel is a cancel, not a timeout/failure.
                if (connectCancelled.get()) return Result.failure(error(E_CANCELLED, "Connect cancelled"))
                if (e is SecurityException) return Result.failure(error(E_PERMISSION, e.message))
                if (timedOut.get()) return Result.failure(error(E_CONNECT_TIMEOUT, "Connect timed out"))
                if (e !is IOException) return Result.failure(error(E_CONNECT_FAILED, e.message))
                lastError = e
                // Fall through to the insecure attempt.
            }
        }
        Log.w(TAG, "RFCOMM connect failed", lastError)
        return Result.failure(error(E_CONNECT_FAILED, lastError?.message))
    }

    override fun write(bytes: ByteArray, chunkSize: Long, chunkDelayMs: Long, callback: (Result<Unit>) -> Unit) {
        if (!writing.compareAndSet(false, true)) {
            callback(Result.failure(error(E_BUSY, "A write is in progress")))
            return
        }
        cancelWriteFlag.set(false)
        // Deviation from Merchant: a shut-down executor answers once instead of throwing on main.
        io.executeOr(onRejected = {
            writing.set(false)
            onMain { callback(Result.failure(error(E_WRITE_FAILED, "Transport shut down"))) }
        }) {
            val stream = output
            if (stream == null) {
                writing.set(false)
                onMain { callback(Result.failure(error(E_NOT_CONNECTED, "Not connected"))) }
                return@executeOr
            }
            val total = bytes.size
            try {
                // Deviation from Merchant: the loop lives in ChunkedWriter (unit-tested).
                val outcome = chunkedWriter.write(stream, bytes, chunkSize, chunkDelayMs, cancelWriteFlag) { sent, all ->
                    onMain { flutterApi?.onWriteProgress(sent.toLong(), all.toLong()) {} }
                }
                when {
                    outcome === ChunkedWriter.Outcome.Done -> {
                        writing.set(false)
                        onMain { callback(Result.success(Unit)) }
                    }
                    // Deviation from Merchant: an IOException after a cancel is the cancel closing
                    // the socket under a blocked write; disconnect() does the cleanup and event.
                    outcome === ChunkedWriter.Outcome.Cancelled || cancelWriteFlag.get() -> {
                        writing.set(false)
                        onMain { callback(Result.failure(error(E_CANCELLED, "Write cancelled"))) }
                    }
                    outcome is ChunkedWriter.Outcome.Failed -> {
                        Log.w(TAG, "Write failed at ${outcome.sent}/$total", outcome.error)
                        closeSocket()
                        writing.set(false)
                        onMain {
                            flutterApi?.onConnectionStateChanged(PrinterConnectionStateDto.DISCONNECTED, E_DISCONNECTED) {}
                            callback(Result.failure(error(E_WRITE_FAILED, outcome.error.message)))
                        }
                    }
                }
            } catch (e: InterruptedException) {
                writing.set(false)
                onMain { callback(Result.failure(error(E_CANCELLED, "Interrupted"))) }
            } catch (e: Exception) {
                // Deviation from Merchant: last resort; every branch above replies as its final
                // step, so reaching here means no reply was sent yet. Never leave `writing` stuck.
                writing.set(false)
                val code = if (cancelWriteFlag.get()) E_CANCELLED else E_WRITE_FAILED
                onMain { callback(Result.failure(error(code, e.message))) }
            }
        }
    }

    override fun cancelWrite() {
        abortIo()
    }

    override fun disconnect(callback: (Result<Unit>) -> Unit) {
        abortIo()
        // The cleanup, event and callback stay on io so a later connect still runs after them.
        val finish = {
            val wasOpen = socket != null
            closeSocket()
            onMain {
                if (wasOpen) {
                    flutterApi?.onConnectionStateChanged(PrinterConnectionStateDto.DISCONNECTED, null) {}
                }
                callback(Result.success(Unit))
            }
        }
        // Deviation from Merchant: a shut-down executor runs the same cleanup and reply right here.
        io.executeOr(onRejected = finish, block = finish)
    }

    /**
     * Deviation from Merchant: Merchant only set the flag and queued the close on io, behind the
     * very write()/connect() it meant to stop. BluetoothSocket.close() is thread-safe and makes a
     * blocked write()/connect() throw IOException, so close straight from the calling thread.
     * State (socket/output fields) is still cleared on io by closeSocket(). Never throws.
     */
    private fun abortIo() {
        cancelWriteFlag.set(true)
        connectCancelled.set(true)
        closeQuietly(connecting)
        closeQuietly(socket)
    }

    /** io thread. Never throws. */
    private fun closeSocket() {
        // Deviation from Merchant: closeQuietly swallows any Exception so a close cannot skip a reply.
        closeQuietly(output)
        closeQuietly(socket)
        output = null
        socket = null
    }

    // ---------------------------------------------------------------------------------
    // Helpers
    // ---------------------------------------------------------------------------------

    /** Deviation from Merchant: a stack that throws from isEnabled reads as "off", not a crash. */
    private fun BluetoothAdapter.isOn(): Boolean =
        try {
            isEnabled
        } catch (_: Exception) {
            false
        }

    private fun onMain(block: () -> Unit) {
        if (Looper.myLooper() == Looper.getMainLooper()) block() else mainHandler.post(block)
    }

    private fun error(code: String, message: String?): PrinterFlutterError =
        PrinterFlutterError(code, message, null)
}
