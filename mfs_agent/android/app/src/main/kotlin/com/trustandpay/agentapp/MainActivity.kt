package com.trustandpay.agentapp

import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity;

import android.content.IntentFilter
import android.net.Uri
import android.graphics.BitmapFactory
import android.os.Build
import androidx.annotation.RequiresApi
import androidx.lifecycle.lifecycleScope
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Date
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

import com.trustandpay.agentapp.service.ImageService
import com.trustandpay.agentapp.service.SmsConsentService
import com.trustandpay.agentapp.service.SimStateReceiver
import com.trustandpay.agentapp.service.SimStateHandler
import com.trustandpay.agentapp.service.SecurityUtilsService
import com.trustandpay.agentapp.service.SecureTransportService
import com.trustandpay.agentapp.service.ScreenGuardService
import com.trustandpay.agentapp.service.BluetoothRadioService
import com.trustandpay.agentapp.printer.BluetoothPrinterService
import com.trustandpay.agentapp.security.SensitiveScreenGuard
import android.view.MotionEvent


class MainActivity : FlutterFragmentActivity() {

    private val PACKAGE_NAME = "com.trustandpay.agentapp"
    private val ALBUM_NAME: String = "TAP"

    private val IMAGE_SERVICE_CHANNEL = "$PACKAGE_NAME/image_service"
    private val SIM_STATE_CHANNEL = "sim_state_listener"
    
    // SecurityUtilsService plugin channel handled internally
    private lateinit var simStateReceiver: SimStateReceiver

    private lateinit var imageService: ImageService

    @RequiresApi(Build.VERSION_CODES.FROYO)
    override fun configureFlutterEngine(flutterEngine: io.flutter.embedding.engine.FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Register the SmsConsentService plugin
        flutterEngine.plugins.add(SmsConsentService())

        // Register security utils plugin
        flutterEngine.plugins.add(SecurityUtilsService())

        // Register SSL-pin verify + X-Risk-Signals plugin
        flutterEngine.plugins.add(SecureTransportService())

        // Register sensitive-screen guard (FLAG_SECURE + overlay defense) plugin
        flutterEngine.plugins.add(ScreenGuardService())

        // Register the enable-bluetooth / bluetooth-settings plugin used by the printer picker
        flutterEngine.plugins.add(BluetoothRadioService())

        // Register the Bluetooth Classic receipt-printer transport (pigeon PrinterHostApi)
        flutterEngine.plugins.add(BluetoothPrinterService())

        imageService = ImageService(applicationContext)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            IMAGE_SERVICE_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveImage" -> {
                    val fileName = call.argument<String>("fileName") ?: "TAP_${Date().time}"
                    val imageBytes = call.argument<ByteArray>("imageBytes")

                    if (imageBytes != null) {
                        val bitmap = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.size)
                        if (bitmap != null) {
                            val imageUri = imageService.saveBitmap(bitmap, fileName)
                            result.success(imageUri.toString())
                        } else {
                            result.error("ERROR", "Failed to save image", null)
                        }
                    } else {
                        result.error("NULL_IMAGE", "Bitmap data is null", null)
                    }
                }

                "openImage" -> {
                    val imagePath = call.argument<String>("imagePath")
                    if (imagePath != null) {
                        imageService.openImage(imagePath, this)
                        result.success(null)
                    } else {
                        result.error("ERROR", "Image path is null", null)
                    }
                }

                "shareImage" -> {
                    val imagePath = call.argument<String>("imagePath")
                    if (imagePath != null) {
                        imageService.shareImage(Uri.parse(imagePath), this)
                        result.success(null)
                    } else {
                        result.error("ERROR", "Image path is null", null)
                    }
                }

                "getFilePath" -> {
                    val uriString = call.argument<String>("uri")
                    val uri = Uri.parse(uriString)
                    val filePath = imageService.getFileFromUri(uri)
                    if (filePath != null) {
                        result.success(filePath)
                    } else {
                        result.error("UNAVAILABLE", "File path not found", null)
                    }
                }

                else -> result.notImplemented()
            }
        }

        /**
         * Sim State Listener
         * */
        val simStateMethodChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SIM_STATE_CHANNEL)
        SimStateHandler.channel = simStateMethodChannel

        simStateMethodChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getSimStates" -> {
                    val simStates = simStateReceiver.getSimStates(applicationContext)
                    result.success(simStates)
                }

                else -> result.notImplemented()
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Register Sim State BroadcastReceiver dynamically
        simStateReceiver = SimStateReceiver()
        val intentFilter = IntentFilter("android.intent.action.SIM_STATE_CHANGED")
        registerReceiver(simStateReceiver, intentFilter)
    }

    /**
     * Record (never drop) touches that arrived through an obscuring window while a sensitive
     * screen (auth / PIN) is up — a soft tapjacking signal. The activity-level entry point sees
     * every touch before any child view consumes it. Mirrors the Customer App's
     * `BaseActivity.dispatchTouchEvent`: DETECT + SIGNAL, never block the user's touch (hard-
     * dropping would lock out blue-light-filter / dimmer / assistive-touch users). Non-sensitive
     * screens are unaffected.
     */
    override fun dispatchTouchEvent(ev: MotionEvent): Boolean {
        if (ScreenGuardService.isSensitiveActive) {
            SensitiveScreenGuard.recordObscuredTouch(ev)
        }
        return super.dispatchTouchEvent(ev)
    }

    override fun onDestroy() {
        super.onDestroy()

        // Clean up the channel to avoid memory leaks
        SimStateHandler.channel = null
    }
}
