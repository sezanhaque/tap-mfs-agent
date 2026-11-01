package com.trustandpay.agentapp.printer

import android.bluetooth.BluetoothDevice

/** Deviation from Merchant: what pair() does for a device's current bond state. */
internal enum class BondAction { CREATE, WAIT, DONE }

/** createBond() returns false while a bond is in progress, so BONDING only waits for the broadcast. */
internal fun bondActionFor(bondState: Int): BondAction =
    when (bondState) {
        BluetoothDevice.BOND_BONDING -> BondAction.WAIT
        BluetoothDevice.BOND_BONDED -> BondAction.DONE
        else -> BondAction.CREATE
    }
