package com.trustandpay.agentapp.printer

/**
 * Deviation from Merchant: holds at most one pigeon callback and answers each exactly once.
 * Main thread only.
 */
internal class PendingCallback<T> {
    private var held: ((Result<T>) -> Unit)? = null

    /** Answers the held callback with [superseded], then holds [next]. */
    fun replace(superseded: Result<T>, next: (Result<T>) -> Unit) {
        settle(superseded)
        held = next
    }

    /** Answers the held callback, if any; later calls are no-ops until the next [replace]. */
    fun settle(result: Result<T>) {
        val callback = held ?: return
        held = null
        callback(result)
    }
}
