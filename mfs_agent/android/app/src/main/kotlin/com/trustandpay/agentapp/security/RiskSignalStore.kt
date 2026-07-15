package com.trustandpay.agentapp.security

/**
 * Process-lifetime holder for *soft* client-side fraud-risk signals.
 *
 * These are signals we deliberately do NOT hard-block on (doing so would lock out legitimate
 * users — e.g. people relying on accessibility services, or anyone on a device below API 31
 * where overlay phishing can't be reliably prevented client-side). Instead we surface them to
 * the backend, which owns the actual risk scoring / compensating controls.
 *
 * Emitted as a single compact JSON header (`X-Risk-Signals`) on every API request: Dart
 * fetches [asHeaderJson] over the `secure_transport` MethodChannel and attaches it in the
 * `ApiClient` request modifier (the Flutter analog of the Customer App's OkHttp interceptor).
 *
 * Mirrors the Customer App's `security/risk/RiskSignalStore.kt` — the nine JSON keys are
 * byte-identical and in identical order so the middleware parses both apps the same way.
 *
 * All fields are `@Volatile`: written from detection (IO / main / platform) threads and read
 * from the Dart-facing channel handler, so reads must always see the latest value.
 *
 * Contract for the server team — `X-Risk-Signals` JSON shape:
 * ```
 * {
 *   "a11yUnknownCount":   Int,        // # of enabled accessibility services we don't recognise
 *   "a11yUnknown":        [String],   // their package ids (capped)
 *   "a11yBlacklisted":    [String],   // enabled services on our known-malicious list (also gated)
 *   "overlayBelowApi31":  Boolean,    // running < API 31: full-overlay phishing not preventable here
 *   "obscuredTouchSeen":  Boolean,    // an obscured touch was observed during a sensitive flow
 *   "sslPinMismatch":     Boolean,    // native SPKI pin check rejected a leaf cert this session
 *   "secLibLoadFailed":   Boolean,    // libtapcodec.so missing/failed to load (tamper indicator)
 *   "installer":          String?,    // installing package id; null = unknown (sideload/clone/restore)
 *   "installerTrusted":   Boolean     // installer is on SecurityConstants.ALLOWED_INSTALLERS
 * }
 * ```
 *
 * Note on `installer`: null does NOT mean malicious — phone-clone/migration tools, backup
 * restores and direct APK installs all report no installer. The backend should weigh a
 * null/untrusted installer, not hard-reject on it.
 *
 * Note on `sslPinMismatch` reachability: a pin mismatch fails that handshake, so the signal
 * can only reach the server on a LATER successful request (e.g. once an interception proxy
 * is out of the path). `secLibLoadFailed` rides every request — connections still succeed
 * under the fail-to-degraded policy (platform TLS validation stays fully enforced).
 *
 * @author Sayedul Haque Sarker Sezan, email: sezansarker@gmail.com
 */
object RiskSignalStore {

    /** Cap the package list we ship in a header so a pathological device can't bloat requests. */
    private const val MAX_PACKAGES = 10

    @Volatile
    private var a11yUnknown: List<String> = emptyList()

    @Volatile
    private var a11yBlacklisted: List<String> = emptyList()

    @Volatile
    private var overlayBelowApi31: Boolean = false

    @Volatile
    private var obscuredTouchSeen: Boolean = false

    @Volatile
    private var sslPinMismatch: Boolean = false

    @Volatile
    private var secLibLoadFailed: Boolean = false

    @Volatile
    private var installer: String? = null

    @Volatile
    private var installerTrusted: Boolean = true

    /** Update the accessibility picture after each `SecurityUtilsService` scan. */
    fun updateAccessibility(blacklisted: List<String>, unknown: List<String>) {
        a11yBlacklisted = blacklisted.take(MAX_PACKAGES)
        a11yUnknown = unknown.take(MAX_PACKAGES)
    }

    /**
     * Record where this install came from, after each `evaluateSecurity` pass. Soft signal
     * only — a null installer (sideload, phone-clone, restore) or one outside the allowlist
     * is a data point for backend risk scoring, never a client-side block.
     */
    fun updateInstaller(installer: String?, trusted: Boolean) {
        this.installer = installer
        this.installerTrusted = trusted
    }

    /**
     * Mark that we're on a runtime where full-overlay phishing can't be reliably prevented
     * client-side (< API 31, where [android.view.Window.setHideOverlayWindows] doesn't exist).
     * Latched on: it's a property of the device, it doesn't toggle back within a session.
     */
    fun markOverlayBelowApi31() {
        overlayBelowApi31 = true
    }

    /**
     * Mark that an obscured touch was observed during a sensitive flow. Detect-only: the touch is
     * ALLOWED through (we no longer drop it — hard-blocking would lock out users running a
     * blue-light filter / screen dimmer / floating assistive-touch app). This only records that an
     * overlay was sitting over a sensitive screen so the backend can weigh it. Latched on.
     */
    fun markObscuredTouchSeen() {
        obscuredTouchSeen = true
    }

    /**
     * Mark that the native SPKI pin check rejected a server leaf certificate (see
     * `SecureTransportService`). The connection itself already failed on the Dart side;
     * this records the event so the backend learns of it on the next request that does
     * get through. Latched on.
     */
    fun markSslPinMismatch() {
        sslPinMismatch = true
    }

    /**
     * Mark that `libtapcodec.so` failed to load (see [TapCodec]). A stripped/missing native
     * lib is a tampering indicator; under the fail-to-degraded policy requests still go out
     * with platform TLS validation, carrying this signal, and the server owns the decision.
     * Latched on.
     */
    fun markSecLibLoadFailed() {
        secLibLoadFailed = true
    }

    /** Compact JSON for the `X-Risk-Signals` header. Built by hand to avoid a JSON dependency. */
    fun asHeaderJson(): String {
        return buildString {
            append('{')
            append("\"a11yUnknownCount\":").append(a11yUnknown.size).append(',')
            append("\"a11yUnknown\":").append(toJsonArray(a11yUnknown)).append(',')
            append("\"a11yBlacklisted\":").append(toJsonArray(a11yBlacklisted)).append(',')
            append("\"overlayBelowApi31\":").append(overlayBelowApi31).append(',')
            append("\"obscuredTouchSeen\":").append(obscuredTouchSeen).append(',')
            append("\"sslPinMismatch\":").append(sslPinMismatch).append(',')
            append("\"secLibLoadFailed\":").append(secLibLoadFailed).append(',')
            val inst = installer
            if (inst == null) append("\"installer\":null,")
            else append("\"installer\":\"").append(escape(inst)).append("\",")
            append("\"installerTrusted\":").append(installerTrusted)
            append('}')
        }
    }

    private fun toJsonArray(values: List<String>): String {
        return values.joinToString(prefix = "[", postfix = "]") { "\"${escape(it)}\"" }
    }

    /** Minimal JSON string escaping — package ids are `[a-zA-Z0-9._]`, but stay defensive. */
    private fun escape(value: String): String {
        return value.replace("\\", "\\\\").replace("\"", "\\\"")
    }
}
