package com.trustandpay.agentapp.service

import android.util.Log
import com.trustandpay.agentapp.BuildConfig
import com.trustandpay.agentapp.security.RiskSignalStore
import com.trustandpay.agentapp.security.TapCodec
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.*
import java.io.ByteArrayInputStream
import java.security.cert.CertificateFactory
import java.security.cert.X509Certificate

/**
 * SecureTransportService — Flutter plugin backing the Level 1 SSL-pin check and the
 * `X-Risk-Signals` header.
 *
 * Mirrors the Customer App's `PinnedTrustManager`, split across the platform boundary:
 * the platform chain validation (trust anchors, expiry, hostname) happens on the Dart
 * side inside `SecureSocket.startConnect`; this service performs the post-delegate pin
 * steps — reconstruct the leaf cert from its DER, derive the SPKI via
 * `publicKey.encoded` (the exact bytes the Customer App hashes), and compare natively
 * through [TapCodec.fmt].
 *
 * Fail-to-degraded policy (identical to the Customer App): a missing native lib or a
 * throwing native check never blocks the connection — platform TLS validation already
 * passed — but latches `secLibLoadFailed` so the backend owns the decision. Only a
 * *configured pin that does not match* rejects, latching `sslPinMismatch`.
 *
 * @author Sayedul Haque Sarker Sezan, email: sezansarker@gmail.com
 */
class SecureTransportService : FlutterPlugin, MethodChannel.MethodCallHandler, CoroutineScope {

    companion object {
        private const val CHANNEL_NAME = "com.trustandpay.agentapp/secure_transport"

        private val TAG = SecureTransportService::class.java.simpleName
    }

    private lateinit var channel: MethodChannel

    // --- CoroutineScope setup ---
    private val job = SupervisorJob()
    override val coroutineContext = Dispatchers.IO + job

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        job.cancel()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "verifyLeafCertificate" -> {
                val der = call.arguments as? ByteArray
                if (der == null) {
                    result.error("BAD_ARGS", "expected leaf certificate DER bytes", null)
                    return
                }
                launchSafe(result) { result.success(verifyLeafCertificate(der)) }
            }

            "getRiskSignalsHeader" -> result.success(RiskSignalStore.asHeaderJson())

            else -> result.notImplemented()
        }
    }

    /**
     * Launches a coroutine and handles exceptions by returning an error to Flutter.
     * Same pattern as [SecurityUtilsService.launchSafe].
     */
    private fun launchSafe(result: MethodChannel.Result, block: suspend CoroutineScope.() -> Unit) {
        launch {
            try {
                block()
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    result.error("SECURE_TRANSPORT_ERROR", e.message, null)
                }
            }
        }
    }

    /**
     * Post-delegate pin verification. [der] is the full leaf certificate in DER form
     * (Dart's `X509Certificate.der`); platform chain validation already passed on the
     * Dart side before this is called.
     *
     * @return true when the connection may proceed (pin match, placeholder-skip, or
     * degraded mode); false only on a configured-pin mismatch.
     */
    private fun verifyLeafCertificate(der: ByteArray): Boolean {
        if (!TapCodec.isLoaded) {
            // Fail-to-degraded: platform validation stands; secLibLoadFailed already
            // latched by the TapCodec loader. Mirrors PinnedTrustManager.
            Log.w(TAG, "native lib unavailable — degraded to platform-only validation")
            return true
        }

        val cert = CertificateFactory.getInstance("X.509")
            .generateCertificate(ByteArrayInputStream(der)) as X509Certificate

        // publicKey.encoded IS the DER-encoded SubjectPublicKeyInfo — the exact bytes
        // the Customer App hashes in PinnedTrustManager. Do NOT change to raw key bytes.
        val spki = cert.publicKey.encoded

        val matches = try {
            TapCodec.fmt(spki)
        } catch (e: Throwable) {
            // Native layer failed at runtime — degrade like a load failure, never block.
            RiskSignalStore.markSecLibLoadFailed()
            if (BuildConfig.DEBUG) {
                Log.e(TAG, "native check threw", e)
            } else {
                Log.w(TAG, "native check threw: ${e.javaClass.simpleName}")
            }
            return true
        }

        if (!matches) {
            RiskSignalStore.markSslPinMismatch()
            Log.w(TAG, "leaf certificate rejected by pin check")
        }
        return matches
    }
}
