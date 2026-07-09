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
