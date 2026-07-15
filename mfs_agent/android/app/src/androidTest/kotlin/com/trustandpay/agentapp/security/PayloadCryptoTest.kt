package com.trustandpay.agentapp.security

import android.util.Base64
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import kotlin.random.Random

/**
 * Instrumented tests for [PayloadCrypto] — must run on a real device/emulator because
 * they exercise the real `libtapcodec.so` offset chain.
 *
 * Mirrors the Customer App's `PayloadCryptoTest`. The KAT vectors below were generated
 * by `ssl-pinning/payload_offset_builder.py` (`kat(...)`) and are the byte-exact
 * cross-platform contract with the Customer App / iOS / the server. Because the agent
 * `PayloadCrypto` takes the environment as a parameter (APP_MODE lives in Dart), both
 * environments are asserted explicitly instead of only the active one.
 *
 * Run: `.\gradlew.bat :app:connectedDebugAndroidTest` (from mfs_agent/android).
 */
@RunWith(AndroidJUnit4::class)
class PayloadCryptoTest {

    companion object {
        // Raw key offsets (base64) — must match what payload_offset_builder.py baked
        // into tapcodec.c. Test code only; never ships in the release APK.
        private const val TEST_OFFSET_B64 = "Ntsxb5qVn3OXtv4+FvX5Ug=="
        private const val PROD_OFFSET_B64 = "WAs+xPy14sfJKw7nvfxcHw=="

        private const val KAT_IV_HEX = "000102030405060708090a0b0c0d0e0f"
        private const val KAT_PLAINTEXT = """{"ping":"kat"}"""

        // Expected Base64(IV ‖ ct) per environment, from payload_offset_builder.py kat().
        private const val KAT_EXPECTED_TEST = "AAECAwQFBgcICQoLDA0ODxRtcfD7vgv5ye/1nTNfbes="
        private const val KAT_EXPECTED_PROD = "AAECAwQFBgcICQoLDA0OD2ItprA7AoQXzQYFhDXl9Aw="
    }

    @Before
    fun nativeLibMustBeLoaded() {
        assertTrue("libtapcodec.so failed to load", TapCodec.isLoaded)
    }

    @Test
    fun roundTrip_allLengths() {
        val cases = listOf(
            ByteArray(0),
            ByteArray(1) { 0x41 },
            Random.nextBytes(15),
            Random.nextBytes(16),
            Random.nextBytes(17),
            Random.nextBytes(4096),
            "héllo wörld 😀🔐 বাংলা".toByteArray(Charsets.UTF_8),
        )
        listOf(false, true).forEach { production ->
            cases.forEachIndexed { i, plaintext ->
                val decrypted = PayloadCrypto.decrypt(
                    PayloadCrypto.encrypt(plaintext, production), production
                )
                assertArrayEquals(
                    "round-trip failed for case #$i (len=${plaintext.size}, production=$production)",
                    plaintext, decrypted,
                )
            }
        }
    }

    @Test
    fun output_isIvPlusCiphertext_withRandomIv() {
        val plaintext = "payload".toByteArray()
        val blob1 = Base64.decode(PayloadCrypto.encrypt(plaintext, true), Base64.NO_WRAP)
        val blob2 = Base64.decode(PayloadCrypto.encrypt(plaintext, true), Base64.NO_WRAP)

        // IV(16) + at least one full padded AES block(16)
        assertTrue("blob too short: ${blob1.size}", blob1.size >= 32)
        // First 16 bytes are the per-request random IV — must differ across calls
        assertFalse(
            "IV repeated across two encrypt calls",
            blob1.copyOfRange(0, 16).contentEquals(blob2.copyOfRange(0, 16)),
        )
    }

    @Test
    fun knownAnswerTest_matchesCrossPlatformVector() {
        val iv = KAT_IV_HEX.chunked(2).map { it.toInt(16).toByte() }.toByteArray()

        // If either fails, the bytes do NOT match the Customer App/iOS/server: diff IV
        // placement, key concatenation order, padding and Base64 flags — do not weaken
        // the test.
        assertEquals(
            "KAT mismatch (production=false)",
            KAT_EXPECTED_TEST,
            PayloadCrypto.encrypt(KAT_PLAINTEXT.toByteArray(Charsets.UTF_8), iv, false),
        )
        assertEquals(
            "KAT mismatch (production=true)",
            KAT_EXPECTED_PROD,
            PayloadCrypto.encrypt(KAT_PLAINTEXT.toByteArray(Charsets.UTF_8), iv, true),
        )
    }

    @Test
    fun nativeOffset_bothSlots_decodeTo16ExpectedBytes() {
        assertArrayEquals(
            "TEST offset slot mismatch",
            Base64.decode(TEST_OFFSET_B64, Base64.NO_WRAP),
            TapCodec.mix(production = false),
        )
        assertArrayEquals(
            "PROD offset slot mismatch",
            Base64.decode(PROD_OFFSET_B64, Base64.NO_WRAP),
            TapCodec.mix(production = true),
        )
    }
}
