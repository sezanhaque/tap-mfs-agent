/*
 * tapcodec.c — native leaf-SPKI SHA-256 pin comparison (Level 1 SSL pinning).
 *
 * WHAT THIS IS (and is not):
 *   Java/Kotlin (OkHttp) still owns the TLS handshake. Only the expected pin values and
 *   the SHA-256 comparison live here, so the pins are not a grep-able base64 string in
 *   smali and the hash is computed natively. This raises the STATIC-analysis bar only.
 *   The jboolean returned to the JVM is trivially hookable by Frida/objection — this is
 *   NOT a defense against dynamic instrumentation. The authoritative controls remain
 *   server-side authorization and Play Integrity; a pin failure surfaces to the backend
 *   as a soft signal via the X-Risk-Signals header (see RiskSignalStore).
 *
 * NAMING: the exported symbol is deliberately nondescript ("fmt" on TapCodec) — no
 * "pin"/"ssl"/"verify" anywhere in the dynamic symbol table. Do not rename it to
 * something descriptive; that would undo the point of this file.
 *
 * PIN FORMAT: each pin is the SHA-256 of the server leaf certificate's DER-encoded
 * SubjectPublicKeyInfo (what `chain[0].publicKey.encoded` returns on the JVM side).
 *
 *   # From a PEM public key:
 *   openssl pkey -pubin -in pubkey.pem -outform der \
 *     | openssl dgst -sha256 -binary | openssl enc -base64
 *
 *   # Live from the server (sanity check):
 *   openssl s_client -connect HOST:443 -servername HOST \
 *     | openssl x509 -pubkey -noout \
 *     | openssl pkey -pubin -outform der \
 *     | openssl dgst -sha256 -binary | openssl enc -base64
 *
 *   NOTE: the hash is over the FULL DER-encoded SPKI, not the raw key bytes.
 *
 * INSERTING THE REAL PINS (see also cpp/README.md):
 *   1. Decode the base64 pin to its 32 raw bytes.
 *   2. XOR each byte with the corresponding K_MASK byte (index-for-index).
 *   3. Paste the 32 XOR'ed bytes into the matching PIN_SLOTS entry below.
 *   That's it — only the two slots (and K_MASK, if you choose to rotate it) are ever
 *   edited. While a slot's PLAINTEXT is all-zero (i.e. its stored bytes equal K_MASK),
 *   that slot is treated as unconfigured; when BOTH slots are unconfigured the check
 *   passes unconditionally, mirroring the EXPECTED_SIGNATURE_SHA256 placeholder-skip
 *   convention in SecurityUtils so an unset pin can never brick a legitimate build.
 *
 *   Author: Sayedul Haque Sarker
 *   Email: sezansarker@gmail.com
 */

#include <jni.h>
#include <stdint.h>
#include <stddef.h>

#include "sha256.h"

#define PIN_LEN   SHA256_BLOCK_SIZE   /* 32 */
#define PIN_SLOTS 2

/*
 * Compile-time XOR key. The expected pins are stored XOR'ed with this key so that no
 * 32-byte pin (nor any base64/hex fragment of it) ever appears in .rodata — verified
 * with `strings libtapcodec.so` (see README). Reconstructed only transiently on the
 * stack in match_digest(), then wiped.
 */
#define K_MASK_BYTES \
    0x5A, 0xC3, 0x7E, 0x19, 0xA4, 0x0D, 0xE2, 0x77, \
    0x3B, 0x98, 0x51, 0xC6, 0x2F, 0x64, 0x8B, 0xD0, \
    0x13, 0xEF, 0x46, 0xAA, 0x71, 0x08, 0xBD, 0x5C, \
    0xE9, 0x32, 0x9F, 0x04, 0xD7, 0x6A, 0xC1, 0x88

static const uint8_t K_MASK[PIN_LEN] = { K_MASK_BYTES };

/*
 * Pin table — stored XOR-obfuscated with K_MASK. A slot holding the placeholder
 * (stored bytes == K_MASK, i.e. plaintext all-zero) is unconfigured.
 *
 * !!! ENFORCEMENT IS LIVE (CURRENT slot configured, set 2026-07-02) with a SINGLE pin.
 * !!! The BACKUP slot is still the TODO placeholder. Until it is filled, a server key
 * !!! rotation to a different keypair bricks TLS for every installed client at once,
 * !!! across Play + Samsung + Huawei + OEM stores that propagate updates unevenly.
 * !!! Fill the BACKUP slot with the NEXT rotation key as soon as it exists.
 */
static const uint8_t PIN_SLOTS_TABLE[PIN_SLOTS][PIN_LEN] = {
    /* CURRENT — api.tapbd.com leaf SPKI SHA-256, set 2026-07-02, verified against the live server.
       Plain pin (base64): xFTyYZJ4uVh1DC25AtAgYYGezr0XXuTJDzeFN4+1MDs=
       pin (hex)        : c454f2619278b958750c2db902d02061819ecebd175ee4c90f3785378fb5303b
       (comment only — never appears in the binary; bytes below are XOR K_MASK). */
    { 0x9E, 0x97, 0x8C, 0x78, 0x36, 0x75, 0x5B, 0x2F,
      0x4E, 0x94, 0x7C, 0x7F, 0x2D, 0xB4, 0xAB, 0xB1,
      0x92, 0x71, 0x88, 0x17, 0x66, 0x56, 0x59, 0x95,
      0xE6, 0x05, 0x1A, 0x33, 0x58, 0xDF, 0xF1, 0xB3 },
    /* TODO(pin): BACKUP public-key SPKI SHA-256 (32 raw bytes, stored XOR-obfuscated). */
    { K_MASK_BYTES },
};

/* Best-effort stack wipe the optimizer can't elide. */
static void wipe(uint8_t *buf, size_t len)
{
    volatile uint8_t *p = buf;
    while (len--) {
        *p++ = 0;
    }
}

/* ═══════════════════════════════════════════════════════════════════════════════
 * Payload-encryption key offset (consumed by security/PayloadCrypto.kt).
 *
 * The 16-byte offset is the static half of the per-request AES-256 key
 * (key = IV(16) || offset(16)). It is stored here through a three-layer chain so
 * that neither the raw bytes, their base64, nor their hex ever appear in .rodata:
 *
 *   forward (offline, payload_offset_builder.py in the ssl-pinning repo):
 *     rawOffset(16) -> base64 (24 ASCII) -> hex (48 ASCII) -> XOR K_OFF_MASK(48)
 *   runtime reversal (below):
 *     MASKED XOR K_OFF_MASK -> hex-decode -> base64-decode -> rawOffset(16)
 *
 * Same honesty note as the pins: this raises the STATIC-analysis bar only. The
 * decoded bytes cross into the JVM and are recoverable by dynamic instrumentation.
 *
 * Two slots: the app talks either to the staging or the production middleware
 * (APP_MODE switch in Dart's AppConstants); the Kotlin side passes which one.
 * ═══════════════════════════════════════════════════════════════════════════════ */

#define OFFSET_RAW_LEN 16
#define OFFSET_B64_LEN 24
#define OFFSET_HEX_LEN 48

/* Mask for the offset chain — independent of the pin K_MASK. MUST match
 * K_OFF_MASK in payload_offset_builder.py byte-for-byte. */
static const uint8_t K_OFF_MASK[OFFSET_HEX_LEN] = {
    0x8D, 0x2F, 0xB6, 0x41, 0xD3, 0x5A, 0x09, 0xE7,
    0x74, 0xC8, 0x1B, 0x92, 0x6E, 0x35, 0xF0, 0xAC,
    0x57, 0x83, 0x2A, 0xDE, 0x40, 0xB1, 0x7C, 0x08,
    0xC5, 0x99, 0x62, 0x3F, 0xEA, 0x16, 0xD8, 0x71,
    0x0B, 0xA4, 0x5D, 0xC2, 0x38, 0x8F, 0xE1, 0x66,
    0x2D, 0x90, 0x4B, 0xF3, 0x17, 0xAE, 0x84, 0x59,
};

/* TEST / staging middleware offset (masked — bytes generated 2026-07-07). */
static const uint8_t OFF_MASKED_TEST[OFFSET_HEX_LEN] = {
    0xB9, 0x4A, 0x81, 0x75, 0xE4, 0x69, 0x3E, 0xDF,
    0x42, 0xFA, 0x28, 0xA7, 0x59, 0x04, 0xC5, 0x9A,
    0x61, 0xE6, 0x19, 0xED, 0x74, 0xD7, 0x49, 0x30,
    0xF2, 0xAD, 0x55, 0x09, 0xD9, 0x22, 0xEA, 0x13,
    0x3F, 0x92, 0x6A, 0xF4, 0x0D, 0xB7, 0xD2, 0x53,
    0x18, 0xA5, 0x7D, 0xC4, 0x24, 0xCA, 0xB7, 0x3D,
};

/* PRODUCTION middleware offset (masked — bytes generated 2026-07-07). */
static const uint8_t OFF_MASKED_PROD[OFFSET_HEX_LEN] = {
    0xB8, 0x18, 0x82, 0x70, 0xE4, 0x69, 0x3B, 0x85,
    0x43, 0xF0, 0x2E, 0xA2, 0x59, 0x0C, 0xC3, 0x9D,
    0x64, 0xB7, 0x1D, 0xED, 0x76, 0x87, 0x48, 0x69,
    0xF1, 0xFB, 0x55, 0x08, 0xD9, 0x21, 0xEE, 0x14,
    0x3C, 0x92, 0x6B, 0xF4, 0x0F, 0xB7, 0xD7, 0x55,
    0x19, 0xA8, 0x7C, 0xC4, 0x24, 0xCA, 0xB7, 0x3D,
};

/* One hex nibble -> value, or -1 on a non-hex character. */
static int hex_nibble(uint8_t c)
{
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

/* Decode `len` hex chars into len/2 bytes. Returns 0 on success. */
static int hex_decode(const uint8_t *hex, size_t len, uint8_t *out)
{
    size_t i;
    for (i = 0; i + 1 < len; i += 2) {
        int hi = hex_nibble(hex[i]);
        int lo = hex_nibble(hex[i + 1]);
        if (hi < 0 || lo < 0) {
            return -1;
        }
        out[i / 2] = (uint8_t) ((hi << 4) | lo);
    }
    return 0;
}

/* One base64 char -> value, '=' -> -2, anything else -> -1. */
static int b64_value(uint8_t c)
{
    if (c >= 'A' && c <= 'Z') return c - 'A';
    if (c >= 'a' && c <= 'z') return c - 'a' + 26;
    if (c >= '0' && c <= '9') return c - '0' + 52;
    if (c == '+') return 62;
    if (c == '/') return 63;
    if (c == '=') return -2;
    return -1;
}

/*
 * Minimal standard-alphabet base64 decoder, sized for exactly the 24-char /
 * 16-byte case used here (out must hold in_len/4*3 bytes). Returns the number
 * of decoded bytes, or -1 on malformed input.
 */
static int b64_decode(const uint8_t *in, size_t in_len, uint8_t *out)
{
    size_t i, o = 0;
    if (in_len == 0 || (in_len & 3u) != 0) {
        return -1;
    }
    for (i = 0; i < in_len; i += 4) {
        int v0 = b64_value(in[i]);
        int v1 = b64_value(in[i + 1]);
        int v2 = b64_value(in[i + 2]);
        int v3 = b64_value(in[i + 3]);

        if (v0 < 0 || v1 < 0) {
            return -1;                       /* '=' illegal in the first two slots */
        }
        if (v2 == -1 || v3 == -1) {
            return -1;
        }
        if (v2 == -2 && v3 != -2) {
            return -1;                       /* "=X" is malformed */
        }
        if ((v2 == -2 || v3 == -2) && i + 4 != in_len) {
            return -1;                       /* padding only allowed in last quad */
        }

        out[o++] = (uint8_t) ((v0 << 2) | (v1 >> 4));
        if (v2 != -2) {
            out[o++] = (uint8_t) (((v1 & 0x0F) << 4) | (v2 >> 2));
        }
        if (v2 != -2 && v3 != -2) {
            out[o++] = (uint8_t) (((v2 & 0x03) << 6) | v3);
        }
    }
    return (int) o;
}

/*
 * Nondescript on purpose (same policy as fmt — no "key"/"offset"/"crypto" in the
 * dynamic symbol table). Reverses the obfuscation chain for the slot selected by
 * `production` and returns the 16 raw offset bytes, or an EMPTY array on any
 * failure. Kotlin (PayloadCrypto) treats an empty result as "sec lib unavailable"
 * and refuses to send plaintext.
 */
JNIEXPORT jbyteArray JNICALL
Java_com_trustandpay_agentapp_security_TapCodec_mix(JNIEnv *env, jobject thiz, jboolean production)
{
    (void) thiz;

    const uint8_t *masked = production ? OFF_MASKED_PROD : OFF_MASKED_TEST;

    uint8_t hex[OFFSET_HEX_LEN];
    uint8_t b64[OFFSET_B64_LEN];
    uint8_t raw[OFFSET_RAW_LEN];
    size_t i;
    int ok = 1;

    for (i = 0; i < OFFSET_HEX_LEN; i++) {
        hex[i] = masked[i] ^ K_OFF_MASK[i];
    }
    if (hex_decode(hex, OFFSET_HEX_LEN, b64) != 0) {
        ok = 0;
    }
    if (ok && b64_decode(b64, OFFSET_B64_LEN, raw) != OFFSET_RAW_LEN) {
        ok = 0;
    }

    jbyteArray result = (*env)->NewByteArray(env, ok ? OFFSET_RAW_LEN : 0);
    if (result != NULL && ok) {
        (*env)->SetByteArrayRegion(env, result, 0, OFFSET_RAW_LEN, (const jbyte *) raw);
    }

    wipe(hex, sizeof(hex));
    wipe(b64, sizeof(b64));
    wipe(raw, sizeof(raw));

    /* result == NULL only if NewByteArray threw OutOfMemoryError; returning NULL
       propagates the pending exception, which the Kotlin side surfaces as a
       failure (never plaintext). */
    return result;
}

/*
 * Constant-time: reconstruct slot `s` (stored XOR key), test "unconfigured" (plaintext
 * all-zero) and "equals digest" by accumulating over all 32 bytes — no early return,
 * no data-dependent branches.
 *
 * Returns 1 only when the slot is configured AND matches the digest; also reports
 * whether the slot was configured via *configured (0/1).
 */
static int match_digest(int s, const uint8_t digest[PIN_LEN], int *configured)
{
    uint8_t pin[PIN_LEN];
    uint8_t diff = 0;   /* accumulates pin XOR digest */
    uint8_t any  = 0;   /* accumulates pin bytes — 0 means unconfigured placeholder */
    size_t i;

    for (i = 0; i < PIN_LEN; i++) {
        pin[i] = PIN_SLOTS_TABLE[s][i] ^ K_MASK[i];
        any  |= pin[i];
        diff |= (uint8_t) (pin[i] ^ digest[i]);
    }
    wipe(pin, PIN_LEN);

    *configured = (any != 0);
    return (any != 0) && (diff == 0);
}

/*
 * Nondescript on purpose — see the file header. Receives the leaf certificate's
 * DER-encoded SubjectPublicKeyInfo, hashes it with the vendored SHA-256 and compares
 * against every configured slot. Returns JNI_TRUE when any configured pin matches, or
 * when no slot is configured yet (placeholder-skip; never brick before pins land).
 */
JNIEXPORT jboolean JNICALL
Java_com_trustandpay_agentapp_security_TapCodec_fmt(JNIEnv *env, jobject thiz, jbyteArray data)
{
    (void) thiz;

    if (data == NULL) {
        return JNI_FALSE;
    }

    jsize len = (*env)->GetArrayLength(env, data);
    /* A DER SPKI is a few hundred bytes (~91 for EC P-256, ~294 for RSA-2048).
       Reject the absurd rather than hash attacker-sized input. */
    if (len <= 0 || len > 8192) {
        return JNI_FALSE;
    }

    jbyte *bytes = (*env)->GetByteArrayElements(env, data, NULL);
    if (bytes == NULL) {
        return JNI_FALSE;
    }

    uint8_t digest[PIN_LEN];
    SHA256_CTX ctx;
    sha256_init(&ctx);
    sha256_update(&ctx, (const BYTE *) bytes, (size_t) len);
    sha256_final(&ctx, digest);

    (*env)->ReleaseByteArrayElements(env, data, bytes, JNI_ABORT);

    int configured_any = 0;
    int matched = 0;
    for (int s = 0; s < PIN_SLOTS; s++) {
        int configured = 0;
        matched |= match_digest(s, digest, &configured);
        configured_any |= configured;
    }
    wipe(digest, PIN_LEN);

    if (!configured_any) {
        /* Both slots are still the TODO(pin) placeholders → not enforced. */
        return JNI_TRUE;
    }
    return matched ? JNI_TRUE : JNI_FALSE;
}
