package com.trustandpay.agentapp.printer

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.IOException
import java.io.OutputStream
import java.util.concurrent.atomic.AtomicBoolean

class ChunkedWriterTest {

    /** Records every write and flush; optionally fails or runs a hook on a given chunk. */
    private class RecordingStream(
        private val failOnChunk: Int? = null,
        private val failure: () -> Exception = { IOException("broken pipe") },
        private val afterChunk: (Int) -> Unit = {},
    ) : OutputStream() {
        val chunks = mutableListOf<ByteArray>()
        var flushes = 0
        val events = mutableListOf<String>()

        override fun write(b: Int) = throw UnsupportedOperationException("byte-by-byte write")

        override fun write(b: ByteArray, off: Int, len: Int) {
            if (failOnChunk == chunks.size) throw failure()
            chunks += b.copyOfRange(off, off + len)
            events += "write"
            afterChunk(chunks.size)
        }

        override fun flush() {
            flushes++
            events += "flush"
        }
    }

    private val sleeps = mutableListOf<Long>()
    private val progress = mutableListOf<Pair<Int, Int>>()
    private val writer = ChunkedWriter { sleeps += it }

    private fun bytes(n: Int) = ByteArray(n) { it.toByte() }

    private fun run(
        stream: RecordingStream,
        data: ByteArray,
        chunkSize: Long = 64,
        delay: Long = 0,
        cancel: AtomicBoolean = AtomicBoolean(false),
    ) = writer.write(stream, data, chunkSize, delay, cancel) { sent, total -> progress += sent to total }

    @Test fun chunksConcatenateToInputInOrderEachWithinChunkSize() {
        val data = bytes(1_000) // 1000 = 15 * 64 + 40, not divisible
        val stream = RecordingStream()

        val outcome = run(stream, data, chunkSize = 64)

        assertSame(ChunkedWriter.Outcome.Done, outcome)
        assertEquals(16, stream.chunks.size)
        assertTrue(stream.chunks.all { it.size <= 64 })
        assertEquals(40, stream.chunks.last().size)
        assertArrayEquals(data, stream.chunks.reduce { a, b -> a + b })
    }

    @Test fun chunkSizeBelowMinimumIsCoercedTo64() {
        val stream = RecordingStream()
        run(stream, bytes(200), chunkSize = 1)
        assertEquals(listOf(64, 64, 64, 8), stream.chunks.map { it.size })
    }

    @Test fun chunkSizeAboveMaximumIsCoercedTo65536() {
        val stream = RecordingStream()
        run(stream, bytes(65_536 * 2 + 1), chunkSize = 10_000_000)
        assertEquals(listOf(65_536, 65_536, 1), stream.chunks.map { it.size })
    }

    @Test fun negativeDelayIsCoercedToZeroAndNeverSleeps() {
        run(RecordingStream(), bytes(200), delay = -5)
        assertEquals(emptyList<Long>(), sleeps)
    }

    @Test fun delayAboveMaximumIsCoercedTo1000() {
        run(RecordingStream(), bytes(200), delay = 5_000)
        assertEquals(listOf(1_000L, 1_000L, 1_000L), sleeps)
    }

    @Test fun flushesAfterEveryChunkSleepsBetweenChunksAndReportsProgress() {
        val stream = RecordingStream()

        run(stream, bytes(200), chunkSize = 64, delay = 20)

        assertEquals(List(4) { listOf("write", "flush") }.flatten(), stream.events)
        assertEquals(4, stream.flushes)
        assertEquals(listOf(20L, 20L, 20L), sleeps) // chunks - 1, none after the last
        assertEquals(listOf(64 to 200, 128 to 200, 192 to 200, 200 to 200), progress)
    }

    @Test fun cancelAfterChunkKStopsWritingAndReturnsCancelled() {
        val cancel = AtomicBoolean(false)
        val stream = RecordingStream(afterChunk = { if (it == 2) cancel.set(true) })

        val outcome = run(stream, bytes(640), cancel = cancel)

        assertSame(ChunkedWriter.Outcome.Cancelled, outcome)
        assertEquals(2, stream.chunks.size)
        assertEquals(2, progress.size)
    }

    @Test fun cancelBeforeStartWritesNothing() {
        val stream = RecordingStream()
        val outcome = run(stream, bytes(640), cancel = AtomicBoolean(true))
        assertSame(ChunkedWriter.Outcome.Cancelled, outcome)
        assertEquals(0, stream.chunks.size)
    }

    @Test fun ioExceptionOnChunkKStopsWritingAndSurfacesTheError() {
        val stream = RecordingStream(failOnChunk = 3)

        val outcome = run(stream, bytes(640))

        assertTrue(outcome is ChunkedWriter.Outcome.Failed)
        outcome as ChunkedWriter.Outcome.Failed
        assertEquals("broken pipe", outcome.error.message)
        assertEquals(192, outcome.sent)
        assertEquals(3, stream.chunks.size)
        assertEquals(3, progress.size)
    }

    @Test fun runtimeExceptionOnChunkKStopsWritingAndSurfacesTheError() {
        // A closed stream on some OEM stacks throws unchecked instead of IOException.
        val stream = RecordingStream(failOnChunk = 2, failure = { IllegalStateException("socket closed") })

        val outcome = run(stream, bytes(640))

        assertTrue(outcome is ChunkedWriter.Outcome.Failed)
        outcome as ChunkedWriter.Outcome.Failed
        assertTrue(outcome.error is IllegalStateException)
        assertEquals("socket closed", outcome.error.message)
        assertEquals(128, outcome.sent)
        assertEquals(2, stream.chunks.size)
        assertEquals(2, progress.size)
    }

    @Test fun emptyInputWritesNothingAndCompletes() {
        val stream = RecordingStream()

        val outcome = run(stream, ByteArray(0), delay = 50)

        assertSame(ChunkedWriter.Outcome.Done, outcome)
        assertEquals(0, stream.chunks.size)
        assertEquals(0, stream.flushes)
        assertEquals(emptyList<Long>(), sleeps)
        assertEquals(emptyList<Pair<Int, Int>>(), progress)
    }
}
