package com.trustandpay.agentapp.printer

import org.junit.Assert.assertEquals
import org.junit.Test

class PendingCallbackTest {

    private val cancelled = Result.failure<Unit>(IllegalStateException("cancelled"))

    @Test
    fun replace_answersThePreviousCallbackOnceAndHoldsTheNewOne() {
        val pending = PendingCallback<Unit>()
        val first = mutableListOf<Result<Unit>>()
        val second = mutableListOf<Result<Unit>>()

        pending.replace(cancelled) { first += it }
        assertEquals(0, first.size)

        pending.replace(cancelled) { second += it }
        assertEquals(listOf(cancelled), first)
        assertEquals(0, second.size)

        pending.settle(Result.success(Unit))
        assertEquals(listOf(cancelled), first)
        assertEquals(listOf(Result.success(Unit)), second)
    }

    @Test
    fun settle_answersOnlyOnce() {
        val pending = PendingCallback<Unit>()
        val replies = mutableListOf<Result<Unit>>()
        pending.replace(cancelled) { replies += it }

        pending.settle(Result.success(Unit))
        pending.settle(cancelled)

        assertEquals(listOf(Result.success(Unit)), replies)
    }

    @Test
    fun settle_withNothingPendingIsANoOp() {
        PendingCallback<Unit>().settle(cancelled)
    }
}
