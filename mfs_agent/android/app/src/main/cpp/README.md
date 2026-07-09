# libtapcodec — Level 1 native SSL pin verification

## What this is (and is not)

OkHttp (Java/Kotlin) still owns the TLS handshake. Only the **expected pin values** and the
**SHA-256 comparison** live in this native library, so the pins are not grep-able base64
strings in smali. The JNI function returns a **boolean to the JVM, which is hookable by
Frida/objection** — this raises the *static*-analysis bar only. The authoritative controls
remain server-side authorization and Play Integrity. Failures feed `RiskSignalStore` and
reach the backend through the existing `X-Risk-Signals` header.

Do **not** confuse this with `SecurityUtils.EXPECTED_SIGNATURE_SHA256` (APK-signature tamper
check, pins *our* signing certs). This library pins the **server's TLS public key**.

## Components

| File | Purpose |
|---|---|
| `sha256.c/.h` | Vendored public-domain SHA-256 (Brad Conte) — self-contained, no OpenSSL |
| `tapcodec.c` | JNI entry point + XOR-obfuscated pin table + constant-time compare |
| Kotlin `utilites/TapCodec.kt` | Crash-safe loader; `external fun fmt(ByteArray): Boolean` |
| Kotlin `security/net/PinnedTrustManager.kt` | Platform validation first, then native SPKI check |

Names are deliberately nondescript (`tapcodec`, `fmt`) — nothing containing
"pin"/"ssl"/"verify" survives into the dynamic symbol table or smali.

## Pin format & generation

Each pin is **SHA-256 over the full DER-encoded SubjectPublicKeyInfo** of the server's leaf
certificate — exactly what `chain[0].publicKey.encoded` returns on the JVM side. **Not** the
raw key bytes.

```sh
# From a PEM public key:
openssl pkey -pubin -in pubkey.pem -outform der \
  | openssl dgst -sha256 -binary | openssl enc -base64

# Live from the server (sanity check):
openssl s_client -connect HOST:443 -servername HOST \
  | openssl x509 -pubkey -noout \
  | openssl pkey -pubin -outform der \
  | openssl dgst -sha256 -binary | openssl enc -base64
```

## Pin status

| Slot | State                                                                                                                |
|---|----------------------------------------------------------------------------------------------------------------------|
| CURRENT | **CONFIGURED** (2026-07-02) — `api.tapbd.com` leaf, pin `xFT...=`, verified against the live server before insertion |
| BACKUP | **TODO placeholder** — enforcement is live with a single pin (accepted risk); fill with the *next* rotation key ASAP |

**Why the BACKUP matters:** a single-pin rotation bricks every installed client at once and
forces a synchronized update across Play + Samsung + Huawei + Chinese OEM stores + iOS,
which propagates unevenly. Pin the *next* key you will rotate to as the backup the moment
it exists.

## Converting a public key to XOR'ed slot bytes — step by step

Worked example below uses the actual CURRENT key. Repeat the same steps for the BACKUP key.

### Step 1 — save the public key as PEM

Put the base64 SPKI block (the `MIIBIjAN...` blob) between PEM markers in `pubkey.pem`:

```
-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAtSMHBrVdzfyrfyBxlw8L
...rest of the base64 lines...
gwIDAQAB
-----END PUBLIC KEY-----
```

### Step 2 — compute the pin (SHA-256 over the DER SPKI)

```sh
openssl pkey -pubin -in pubkey.pem -outform der \
  | openssl dgst -sha256 -binary | openssl enc -base64
```

Expected output for the CURRENT key:

```
xFT...=
```

Sanity-check the same pin straight off the live server (must print the identical base64):

```sh
openssl s_client -connect api.tapbd.com:443 -servername api.tapbd.com </dev/null 2>/dev/null \
  | openssl x509 -pubkey -noout \
  | openssl pkey -pubin -outform der \
  | openssl dgst -sha256 -binary | openssl enc -base64
```

If the two differ, STOP — the key you were given is not what the server is serving, and
inserting it would break TLS for every user immediately.

### Step 3 — XOR the pin with K_MASK to get the slot bytes

The pins are never stored plaintext in the binary; each byte is XOR'ed index-for-index with
the 32-byte `K_MASK` from `tapcodec.c`. This helper prints a ready-to-paste C initializer:

```sh
python - <<'EOF'
import base64
# K_MASK — must byte-for-byte match K_MASK_BYTES in tapcodec.c
MASK = bytes([0x5A,0xC3,0x7E,0x19,0xA4,0x0D,0xE2,0x77,0x3B,0x98,0x51,0xC6,0x2F,0x64,0x8B,0xD0,
              0x13,0xEF,0x46,0xAA,0x71,0x08,0xBD,0x5C,0xE9,0x32,0x9F,0x04,0xD7,0x6A,0xC1,0x88])
pin = base64.b64decode("xFT...=")  # <- paste pin base64
assert len(pin) == 32, "pin must be exactly 32 bytes"
obf = [b ^ m for b, m in zip(pin, MASK)]
for i in range(0, 32, 8):
    print("      " + ", ".join(f"0x{b:02X}" for b in obf[i:i+8]) + ("," if i < 24 else ""))
EOF
```

Expected output for the CURRENT key (this is what sits in slot 0 of `PIN_SLOTS_TABLE`):

```
      0x9E, xxxx, 0x2F,
      0x4E, xxxx, 0xB1,
      0x92, xxxx, 0x95,
      0xE6, xxxx, 0xB3
```

### Step 4 — paste, rebuild, verify

1. Replace the target slot's `{ K_MASK_BYTES }` (or old bytes) in `PIN_SLOTS_TABLE` in
   `tapcodec.c` with the initializer from step 3. Nothing else changes.
2. Rebuild: `.\gradlew.bat :app:assembleDebug`
3. Install on a real device and confirm an API call succeeds (a pin/server mismatch shows
   as `SSLHandshakeException: certificate not trusted for this application`).
4. Confirm obfuscation held — both greps must return nothing:
   ```sh
   strings <path>/libtapcodec.so | grep -i 'xFTyYZJ4'        # base64 fragment
   strings <path>/libtapcodec.so | grep -i 'c454f261'        # hex fragment
   ```

Only the two slots (and `K_MASK`, if you choose to rotate it too) are ever edited.
Reverting a slot to unconfigured = paste `{ K_MASK_BYTES }` back. While ALL slots are
unconfigured the check passes unconditionally (mirrors the `EXPECTED_SIGNATURE_SHA256`
placeholder-skip convention — an unset pin can never brick a build).

## Failure policy (reviewed decision: fail-to-degraded)

* **Pin mismatch** → `CertificateException` (connection fails) + latched `sslPinMismatch`
  signal. The failed handshake can't carry the header; the backend learns on the next
  successful request.
* **Native lib missing / load failure** (tamper indicator) → platform TLS validation stays
  fully enforced, pin check skipped, latched `secLibLoadFailed` signal rides
  `X-Risk-Signals` on every request. Never a silent full-trust pass, never a brick.
* No broad catch-all swallows exceptions: debug builds log the full stack trace, release
  logs the class name and always emits the signal.

## Verification checklist

1. **Wrong-pin test** — set a deliberately wrong (non-zero) pin in slot 0, rebuild, fire any
   API call: expect `SSLPeerUnverifiedException`/`CertificateException` and
   `"sslPinMismatch":true` in `RiskSignalStore.asHeaderJson()`.
2. **strings check** — pins must not be recoverable from the binary:
   ```sh
   strings app/build/intermediates/merged_native_libs/release/*/out/lib/arm64-v8a/libtapcodec.so \
     | grep -iE '(pin|ssl|cert|<first-8-hex-chars-of-pin>|<base64-fragment>)'
   # → no output
   ```
3. **Symbol check** — stripped + hidden visibility:
   ```sh
   $NDK/toolchains/llvm/prebuilt/*/bin/llvm-nm -D libtapcodec.so
   # → only Java_com_trustandpay_customer_utilites_TapCodec_fmt (+ libc imports)
   ```
4. **Lib-missing test** — temporarily change `System.loadLibrary("tapcodec")` to a bogus
   name: app must not crash, `"secLibLoadFailed":true` must appear in `X-Risk-Signals`,
   debug log must show the `UnsatisfiedLinkError`, requests must still succeed.
5. **Regression** — with placeholder pins, all API calls succeed and the existing
   interceptors (`ResponseStatusInterceptor`, auth headers, `X-Risk-Signals`) still run.
