package com.trustandpay.agentapp.printer

import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.Closeable
import java.io.IOException
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger

class SafeIoTest {

    private class Throwing(private val failure: Throwable) : Closeable {
        var closes = 0
        override fun close() {
            closes++
            throw failure
        }
    }

    @Test
    fun closeQuietly_swallowsIOException() = assertSwallowed(IOException("socket closed"))

    @Test
    fun closeQuietly_swallowsRuntimeException() = assertSwallowed(IllegalStateException("stack bug"))

    @Test
    fun closeQuietly_swallowsSecurityException() = assertSwallowed(SecurityException("no BLUETOOTH_CONNECT"))

    @Test
    fun closeQuietly_acceptsNull() = closeQuietly(null)

    @Test
    fun closeQuietly_letsErrorThrough() {
        assertThrows(OutOfMemoryError::class.java) { closeQuietly(Throwing(OutOfMemoryError())) }
    }

    private fun assertSwallowed(failure: Exception) {
        val c = Throwing(failure)
        closeQuietly(c)
        assertEquals(1, c.closes)
    }

    @Test
    fun executeOr_runsBlockOnLiveExecutor() {
        val executor = Executors.newSingleThreadExecutor()
        val ran = CountDownLatch(1)
        val rejected = AtomicInteger(0)
        try {
            executor.executeOr(onRejected = { rejected.incrementAndGet() }) { ran.countDown() }
            assertTrue(ran.await(5, TimeUnit.SECONDS))
            assertEquals(0, rejected.get())
        } finally {
            executor.shutdown()
        }
    }

    @Test
    fun executeOr_callsOnRejectedOnceOnShutDownExecutor() {
        val executor = Executors.newSingleThreadExecutor()
        executor.shutdown()
        val ran = AtomicInteger(0)
        val rejected = AtomicInteger(0)

        executor.executeOr(onRejected = { rejected.incrementAndGet() }) { ran.incrementAndGet() }

        assertTrue(executor.awaitTermination(5, TimeUnit.SECONDS))
        assertEquals(1, rejected.get())
        assertEquals(0, ran.get())
    }
}
