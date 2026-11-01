package com.trustandpay.agentapp.printer

import android.bluetooth.BluetoothDevice
import org.junit.Test
import org.junit.Assert.assertEquals

class BondActionTest {
    @Test fun noneCreatesBond() = assertEquals(BondAction.CREATE, bondActionFor(BluetoothDevice.BOND_NONE))

    @Test fun bondingWaitsForTheBroadcast() = assertEquals(BondAction.WAIT, bondActionFor(BluetoothDevice.BOND_BONDING))

    @Test fun bondedIsAlreadyDone() = assertEquals(BondAction.DONE, bondActionFor(BluetoothDevice.BOND_BONDED))
}
