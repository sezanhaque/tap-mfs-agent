package com.trustandpay.agentapp.security

import android.util.Base64
import androidx.annotation.VisibleForTesting
import java.io.IOException
import java.security.SecureRandom
import java.util.Arrays
import javax.crypto.Cipher
import javax.crypto.spec.IvParameterSpec
import javax.crypto.spec.SecretKeySpec

/**
 * Application-layer AES-256-CBC payload encryption — defense-in-depth on top of TLS +
 * the Level 1 pin check in `PinnedIoClient`/`SecureTransportService`.
 *
 * Mirrors the Customer App's `security/crypto/PayloadCrypto.kt`. Crypto contract, shared
 * **byte-for-byte** with the Customer App, iOS and the server middleware — do not change
 * one side without the others:
 * ```
 *   key(32) = IV(16) ‖ keyOffset(16)     raw concatenation, no delimiter
 *   IV       random per request (SecureRandom); also used as the CBC IV
 *   cipher   AES/CBC/PKCS5Padding (PKCS5 == PKCS7 for AES)
 *   output   Base64( IV(16, cleartext) ‖ ciphertext ), NO_WRAP
 * ```
 * The IV rides cleartext at the front: decryption must read it *before* it can rebuild
 * the key, so it can never live inside the encrypted region.
 *
 * The 16-byte key offset is stored obfuscated inside `libtapcodec.so` and de-obfuscated
 * at runtime by [TapCodec.mix]. Per-environment: the Customer App reads its manual
 * BASE_URL switch; here the APP_MODE switch lives in Dart's AppConstants, so callers
 * (the `secure_transport` channel handler) pass [production] explicitly per call — the
 * only structural difference from the Customer App file.
 *
 * Fail-safe: if the native lib is missing or the offset can't be recovered, encryption
 * **throws** [SecLibUnavailableException] (an [IOException]; the channel handler surfaces
 * it as a PlatformException, so the Dart request fails cleanly) and latches
 * [RiskSignalStore.markSecLibLoadFailed] — the request is never sent as plaintext.
 *
 * @author Sayedul Haque Sarker Sezan, email: sezansarker@gmail.com
 */
object PayloadCrypto {

    private const val IV_LEN = 16
    private const val OFFSET_LEN = 16
    private const val TRANSFORMATION = "AES/CBC/PKCS5Padding"

    private val secureRandom = SecureRandom()

    /**
     * Thrown when the native offset is unavailable; extends [IOException] so the caller
     * treats it as a normal transport failure instead of crashing the calling thread.
     */
    class SecLibUnavailableException(message: String) : IOException(message)

    /** Encrypts [plaintext] with a fresh random IV. See the class contract. */
    fun encrypt(plaintext: ByteArray, production: Boolean): String {
        val iv = ByteArray(IV_LEN).also { secureRandom.nextBytes(it) }
        return encrypt(plaintext, iv, production)
    }

    /**
     * Fixed-IV overload — exists ONLY so the Known-Answer Test can reproduce the
     * cross-platform vector. Production callers must use the random-IV [encrypt].
     */
    @VisibleForTesting
    internal fun encrypt(plaintext: ByteArray, iv: ByteArray, production: Boolean): String {
        require(iv.size == IV_LEN) { "IV must be $IV_LEN bytes" }
        val offset = requireOffset(production)
        val key = iv + offset
        try {
            val cipher = Cipher.getInstance(TRANSFORMATION)
            cipher.init(Cipher.ENCRYPT_MODE, SecretKeySpec(key, "AES"), IvParameterSpec(iv))
            val ciphertext = cipher.doFinal(plaintext)
            return Base64.encodeToString(iv + ciphertext, Base64.NO_WRAP)
        } finally {
            Arrays.fill(key, 0)
            Arrays.fill(offset, 0)
        }
    }

    /**
     * Decrypts a `Base64(IV ‖ ciphertext)` blob produced by the server middleware.
     * Throws on malformed input — the Dart interceptor catches and falls back to the
     * raw body.
     */
    fun decrypt(blob: String, production: Boolean): ByteArray {
        val raw = Base64.decode(blob, Base64.NO_WRAP)
        require(raw.size > IV_LEN) { "blob too short: ${raw.size} bytes" }
        val iv = raw.copyOfRange(0, IV_LEN)
        val ciphertext = raw.copyOfRange(IV_LEN, raw.size)
        val offset = requireOffset(production)
        val key = iv + offset
        try {
            val cipher = Cipher.getInstance(TRANSFORMATION)
            cipher.init(Cipher.DECRYPT_MODE, SecretKeySpec(key, "AES"), IvParameterSpec(iv))
            return cipher.doFinal(ciphertext)
        } finally {
            Arrays.fill(key, 0)
            Arrays.fill(offset, 0)
        }
    }

    /**
     * Fetches the environment-appropriate key offset from native, enforcing the
     * no-plaintext fail-safe (same policy as the pin check's fail-to-degraded —
     * except here the call must fail outright, since "degraded" would mean plaintext).
     */
    private fun requireOffset(production: Boolean): ByteArray {
        if (!TapCodec.isLoaded) {
            RiskSignalStore.markSecLibLoadFailed()
            throw SecLibUnavailableException("native lib not loaded")
        }
        val offset = TapCodec.mix(production = production)
        if (offset.size != OFFSET_LEN) {
            RiskSignalStore.markSecLibLoadFailed()
            throw SecLibUnavailableException("offset unavailable")
        }
        return offset
    }
}
