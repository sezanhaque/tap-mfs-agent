package com.trustaxiatapay.agentapp

import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity;

import android.net.Uri
import android.graphics.BitmapFactory
import android.os.Build
import androidx.annotation.NonNull
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.MethodChannel
import java.util.Date

import com.trustaxiatapay.agentapp.service.ImageService
import com.trustaxiatapay.agentapp.service.SmsConsentService


class MainActivity : FlutterFragmentActivity() {

    private val IMAGE_SERVICE_CHANNEL = "com.trustaxiatapay.agentapp/image_service"
    private val ALBUM_NAME: String = "TAP"
    private lateinit var imageService: ImageService

    @RequiresApi(Build.VERSION_CODES.FROYO)
    override fun configureFlutterEngine(flutterEngine: io.flutter.embedding.engine.FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Register the SmsConsentService plugin
        flutterEngine.plugins.add(SmsConsentService())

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
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

//        val telephonyManager = getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager
//        if (telephonyManager != null) {
//            val monitor = StateMonitor()
//            telephonyManager.listen(monitor, LISTEN_SERVICE_STATE)
//        }
    }

//    private val tag = "STATE_MONITOR"
//
//    private inner class StateMonitor : PhoneStateListener() {
//        @Deprecated("Deprecated in Java")
//        override fun onCallStateChanged(state: Int, phoneNumber: String?) {
//            when (state) {
//                TelephonyManager.CALL_STATE_IDLE -> Log.d(tag, "IDLE")
//                TelephonyManager.CALL_STATE_OFFHOOK -> Log.d(tag, "OFF-HOOK")
//                TelephonyManager.CALL_STATE_RINGING -> Log.d(tag, "RINGING")
//            }
//        }
//    }
}
