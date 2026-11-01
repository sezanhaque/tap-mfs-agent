package com.trustandpay.agentapp.printer

import java.io.IOException
import java.io.OutputStream
import java.util.concurrent.atomic.AtomicBoolean

/**
 * The write loop of [BluetoothPrinterService], pulled out so it can be tested off-device.
 * Same behaviour as Merchant's inline loop: chunk size clamped to 64..65 536, delay to
 * 0..1 000 ms, a flush after every chunk, progress after every chunk, a pause between chunks
 * but not after the last, and the cancel flag checked before each chunk.
 *
 * [sleep] is injectable so tests do not sleep; it may throw [InterruptedException], which is
 * left to the caller. Any [IOException] or [RuntimeException] from the stream ends the loop as
 * [Outcome.Failed] (a socket closed by cancel may throw either, depending on the OEM stack).
 */
class ChunkedWriter(private val sleep: (Long) -> Unit = { Thread.sleep(it) }) {

    sealed class Outcome {
        object Done : Outcome()
        object Cancelled : Outcome()

        /** [sent] bytes went out before [error]; nothing more was written. */
        class Failed(val error: Exception, val sent: Int) : Outcome()
    }

    fun write(
        stream: OutputStream,
        bytes: ByteArray,
        chunkSize: Long,
        chunkDelayMs: Long,
        cancel: AtomicBoolean,
        onProgress: (sent: Int, total: Int) -> Unit,
    ): Outcome {
        val chunk = chunkSize.coerceIn(64L, 65_536L).toInt()
        val delay = chunkDelayMs.coerceIn(0L, 1_000L)
        val total = bytes.size
        var offset = 0
        try {
            while (offset < total) {
                if (cancel.get()) return Outcome.Cancelled
                val end = minOf(offset + chunk, total)
                stream.write(bytes, offset, end - offset)
                stream.flush()
                offset = end
                onProgress(offset, total)
                if (delay > 0 && offset < total) sleep(delay)
            }
        } catch (e: IOException) {
            return Outcome.Failed(e, offset)
        } catch (e: RuntimeException) {
            return Outcome.Failed(e, offset)
        }
        return Outcome.Done
    }
}
