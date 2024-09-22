package com.trustaxiatapay.agentapp

import android.content.Context
import android.os.Bundle
import android.telephony.PhoneStateListener
import android.telephony.PhoneStateListener.LISTEN_CALL_STATE
import android.telephony.PhoneStateListener.LISTEN_SERVICE_STATE
import android.telephony.TelephonyManager
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterFragmentActivity;
import io.flutter.plugins.GeneratedPluginRegistrant

class MainActivity: FlutterFragmentActivity () {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val telephonyManager = getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager
        if (telephonyManager != null) {
            val monitor = StateMonitor()
            telephonyManager.listen(monitor, LISTEN_SERVICE_STATE)
        }
    }
    private val tag = "STATE_MONITOR"

    private inner class StateMonitor : PhoneStateListener() {
        override fun onCallStateChanged(state: Int, phoneNumber: String?) {
            when (state) {
                TelephonyManager.CALL_STATE_IDLE -> Log.d(tag, "IDLE")
                TelephonyManager.CALL_STATE_OFFHOOK -> Log.d(tag, "OFF-HOOK")
                TelephonyManager.CALL_STATE_RINGING -> Log.d(tag, "RINGING")
            }
        }
    }

}
