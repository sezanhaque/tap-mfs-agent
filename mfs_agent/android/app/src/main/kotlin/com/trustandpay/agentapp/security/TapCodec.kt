package com.trustandpay.agentapp.security

import android.util.Log
import com.trustandpay.agentapp.BuildConfig

/**
 * Loader for the app's small native utility library (`libtapcodec.so`).
 *
 * The library holds the Level 1 SSL-pin comparison: SHA-256 of the server leaf
 * certificate's DER-encoded SubjectPublicKeyInfo, compared natively against
 * XOR-obfuscated expected pins (see `src/main/cpp/tapcodec.c`). Names here are
 * deliberately nondescript — no "pin"/"ssl"/"verify" in anything that survives into
 * the APK (class/method names ship; this comment does not).
 *
 * Mirrors the Customer App's `utilites/TapCodec.kt` — same native module, same pin
 * table, same fail-to-degraded policy; only the caller (Flutter MethodChannel via
 * `SecureTransportService`) differs.
 *
 * IMPORTANT — honest scope: the [Boolean] returned by [fmt] crosses back into the JVM
 * and is trivially hookable by dynamic instrumentation. This layer only keeps the pin
 * out of grep-able smali (static-analysis hardening). The authoritative controls are
 * server-side; failures feed [RiskSignalStore] exactly like the accessibility scanner.
 *
 * A missing/failed native lib is itself a tampering indicator (e.g. the `.so` stripped
 * out of a repackaged APK) — it must never crash the app, and never be silently
 * swallowed either: the loader latches [RiskSignalStore.markSecLibLoadFailed] and
 * surfaces the failure in logs (full stack trace on debug builds).
 *
 * @author Sayedul Haque Sarker Sezan, email: sezansarker@gmail.com
 */
object TapCodec {

    private const val TAG = "TapCodec"

    /**
     * True when `libtapcodec.so` loaded successfully. When false the transport
     * degrades to platform-only validation (fail-to-degraded policy) and the backend
     * is told via the `secLibLoadFailed` risk signal. Never call [fmt] while false.
     */
    @Volatile
    var isLoaded: Boolean = false
        private set

    init {
        isLoaded = try {
            System.loadLibrary("tapcodec")
            true
        } catch (e: Throwable) {
            // No broad silent catch (see the safeCheck lesson that masked the
            // accessibility scanner): signal in release, surface in debug.
            RiskSignalStore.markSecLibLoadFailed()
            if (BuildConfig.DEBUG) {
                Log.e(TAG, "native lib load failed", e)
            } else {
                Log.w(TAG, "native lib load failed: ${e.javaClass.simpleName}")
            }
            false
        }
    }

    /**
     * Natively hashes [data] (the leaf certificate's DER SubjectPublicKeyInfo) with
     * SHA-256 and compares it — constant-time — against the obfuscated pin table.
     *
     * Returns true when a configured pin matches, or when the pin table still holds
     * only the `TODO(pin)` placeholders (not enforced yet — mirrors the
     * `SecurityConstants.EXPECTED_SIGNATURE_SHA256` placeholder-skip convention).
     */
    external fun fmt(data: ByteArray): Boolean

    /**
     * Returns the de-obfuscated 16-byte payload-encryption key offset for the selected
     * environment ([production] follows the APP_MODE switch in Dart's AppConstants,
     * passed over the `secure_transport` channel), or an **empty array** when the
     * native chain fails — callers must treat empty as "unavailable" and never fall
     * back to sending plaintext (see [PayloadCrypto]).
     *
     * Deliberately nondescript name, same policy as [fmt]: nothing resembling
     * "key"/"offset"/"crypto" survives into the dynamic symbol table. Never call while
     * [isLoaded] is false.
     */
    external fun mix(production: Boolean): ByteArray
}
