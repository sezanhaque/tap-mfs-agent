package com.trustandpay.agentapp.printer

import java.io.Closeable
import java.util.concurrent.Executor
import java.util.concurrent.RejectedExecutionException

// Deviation from Merchant: pure helpers so the transport's last-resort guards are unit-tested.

/**
 * Closes [c], swallowing any [Exception]: some Bluetooth stacks throw unchecked exceptions when a
 * socket is closed under a blocked connect()/write(). [Error] (OOM etc.) still propagates.
 */
internal fun closeQuietly(c: Closeable?) {
    try {
        c?.close()
    } catch (_: Exception) {
    }
}

/**
 * Runs [block] on this executor; if it refuses (shut down after the engine detached), runs
 * [onRejected] on the calling thread instead of throwing [RejectedExecutionException] there.
 */
internal fun Executor.executeOr(onRejected: () -> Unit, block: () -> Unit) {
    try {
        execute(block)
    } catch (_: RejectedExecutionException) {
        onRejected()
    }
}
