package com.trustaxiatapay.agentapp.service

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.telephony.TelephonyManager
import io.flutter.plugin.common.MethodChannel

/**
 * A Sim State Receiver for Flutter to handle SIM state changes.
 *
 * It will listen for SIM state changes and will return the current SIM state.
 *
 * It will support multiple sim cards.
 *
 * @author : Sayedul Haque Sarker Sezan
 *           sezansarker@gmail.com
 * */
class SimStateReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context?, intent: Intent?) {
        if (intent?.action == "android.intent.action.SIM_STATE_CHANGED") {
            context?.let {
                val simState = getSimStates(it)
                SimStateHandler.channel?.invokeMethod("onSimStateChanged", simState)
            }
        }
    }

    /**
     * Get the current SIM states for all SIM cards.
     *
     * @param context [Context]
     * @return [Map] with keys "simStates" and "hasSim"
     *
     * Steps:
     * 1. Get the sim count.
     * 2. Check each sim state.
     * 3. Return the sim states.
     * */
    fun getSimStates(context: Context): Map<String, Any> {
        val telephonyManager =
            context.getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager
        val simCount = telephonyManager.phoneCount
        val simStates = mutableListOf<String>()

        for (i in 0 until simCount) {
            val simState = telephonyManager.getSimState(i)
            simStates.add(mapSimState(simState))
        }

        return mapOf(
            "simStates" to simStates,
            "hasSim" to simStates.any { it == "READY" }
        )
    }

    /**
     * Map the sim state to a string representation.
     *
     * @param state [int]
     * @return [String]
     * */
    private fun mapSimState(state: Int): String {
        return when (state) {
            TelephonyManager.SIM_STATE_READY -> "READY"
            TelephonyManager.SIM_STATE_ABSENT -> "ABSENT"
            TelephonyManager.SIM_STATE_PIN_REQUIRED -> "PIN_REQUIRED"
            TelephonyManager.SIM_STATE_PUK_REQUIRED -> "PUK_REQUIRED"
            TelephonyManager.SIM_STATE_NETWORK_LOCKED -> "NETWORK_LOCKED"
            else -> "UNKNOWN"
        }
    }
}


object SimStateHandler {
    var channel: MethodChannel? = null
}