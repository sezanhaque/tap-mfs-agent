GOAL
In the TAP Agent App (Flutter, GetX for state management + DI), deliver two
production-grade, defense-in-depth features following clean architecture:
PART A — Device security hardening (parity with our Kotlin TAP Customer App)
PART B — A correct global "no internet" gate (replace the existing weak one)

This is CLIENT-SIDE DEFENSE-IN-DEPTH. Server-side authorization remains the real
security perimeter — do not treat these checks as the primary control.

FIRST, BEFORE WRITING CODE
- Platform scope: Android-only.
- Inventory existing code:
    * Find the current internet/connectivity check implementation and ALL its call
      sites and the dialog/UI it shows. We will REPLACE it — build the new one, then
      remove the old code and rewire cleanly (no dead code, no double dialogs).
      You need to check network_service_controller.dart.
    * Find the existing Flutter security utilities (currently covers: isRooted,
      isRootedDetailed, isEmulator, isDebugBuild, isAdbEnabled) and any native
      Android (Kotlin) security code already present. SecurityUtilsService.kt,
      security_utils.dart.
- Confirm GetX wiring conventions used in this repo (GetMaterialApp, bindings,
  GetxService for permanent singletons) and follow them.
- Report the inventory and your plan before implementing.

ARCHITECTURE (both features)
Clean architecture, three layers:
- domain: entities, repository interfaces, use cases (pure Dart, no Flutter/plugin imports)
- data: repository implementations + data sources (platform channels, plugins, http)
- presentation: GetX services/controllers + dialogs/widgets
  Process-lifetime singletons via GetxService (registered permanent). Cancel every
  StreamSubscription and remove every observer in onClose. No memory leaks, low RAM,
  no busy loops, no polling timers.

──────────────────────────────────────────────
PART A — SECURITY HARDENING
──────────────────────────────────────────────
Reach PARITY with the Kotlin TAP Customer App. The native detection MUST cover:
- Rooted device (aggregate + detailed flags map: keep isRooted + isRootedDetailed)
- Emulator
- Debug build (debuggable runtime)
- Debugger ATTACHED (distinct from debug build)
- USB/ADB debugging enabled  -> classify as RECOVERABLE
- Tamper / repackaging:
    * Signature verification against TWO trusted cert hashes
      (Play App Signing re-sign key + our release keystore) — multi-channel distribution
    * Package-name check
    * Installer-source check, but ENFORCEMENT DISABLED BY DEFAULT
      (ENFORCE_INSTALLER_SOURCE = false) — we ship to Google Play, Samsung
      Galaxy Store, and Chinese OEM stores; enforcing it causes false positives.
      Implement it, gate it behind the flag, default off.
- Hooking frameworks: Frida / Xposed / Substrate

IMPLEMENTATION
- Prefer PORTING our existing Kotlin SecurityUtils detection logic into this Flutter
  app's android/ native source, exposed to Dart via a single MethodChannel
  (e.g. "tap_agent/security"). Reuse our two-cert-hash and detector logic so behavior
  matches the Customer App. Evaluate freerasp as an alternative and tell me the
  tradeoff, but default to the port for behavioral parity.
- Dart domain: SecurityStatus (aggregate bool + detailed Map<Threat,bool>),
  Threat severity classification (BLOCKING vs RECOVERABLE), SecurityRepository
  interface, EvaluateDeviceSecurity use case.

STARTUP GATE (mirror our Kotlin SecurityGateManager two-tier dialog)
- A permanent GetxService runs the evaluation at app startup.
- TWO-TIER dialog:
    * BLOCKING (root, hooks, tamper/repackaging, debugger): non-dismissible, no path
      forward — app stays gated.
    * RECOVERABLE (ADB enabled): explain the issue; user disables it and retries;
      re-evaluate on retry.
- Dialog must open over ANY route (use Get.dialog on the root navigator,
  barrierDismissible: false, block back via PopScope). Guard against stacking
  multiple dialogs. Re-evaluate on app resume.

──────────────────────────────────────────────
PART B — NO-INTERNET GATE (replace existing)
──────────────────────────────────────────────
A device having a network transport (WiFi/cellular) does NOT mean it has internet —
captive portals and dead upstreams report as connected. So:

- Connectivity-CHANGE events: use connectivity_plus (transport up/down) as a TRIGGER only.
- ACTIVE REACHABILITY PROBE is the AUTHORITY: HTTP HEAD/GET to NEUTRAL high-availability
  generate_204 endpoints (e.g. Google + Cloudflare), short timeout (~1.5–2s), race them,
  succeed on first 204/2xx, treat redirect/login page as OFFLINE (captive portal).
  NEVER probe our own backend — backend-down is not "no internet".
- Mark ONLINE only when the probe succeeds. Transport-up merely fires a probe.

ORCHESTRATION (permanent GetxService)
- Expose Rx<bool> isOnline. Debounce change events (~300–500ms) to avoid flapping.
- Run a probe on exactly three triggers: (a) connectivity-change event,
  (b) app foreground/resume (WidgetsBindingObserver -> resumed), (c) Retry button.
  NO periodic polling.

DIALOG
- Non-dismissible: barrierDismissible false, back-press blocked (PopScope), no outside-tap close.
- Opens over ANY screen of ANY route; survives navigation and app minimize/resume;
  closes ONLY when a probe confirms internet.
- Retry button -> re-runs probe, shows spinner + disables button while checking,
  brief feedback if still offline.
- Single-dialog guard (no stacking). Auto-dismiss when isOnline flips true.
- Check existing dialog _showNoInternetDialog from network_service_controller.dart

LEAK & EFFICIENCY (both parts)
- Cancel all StreamSubscriptions and remove WidgetsBindingObserver in onClose.
- Single connectivity listener; single security channel.
- No Activity/context retained anywhere it can leak; no polling; debounce to avoid storms.

DELIVERABLES & SELF-VALIDATION (do not stop until done)
1. All domain/data/presentation files + native Kotlin (and iOS if in scope) + GetX
   bindings/registration in main()/initial binding.
2. Remove the old internet-check code and rewire; confirm no orphaned references.
3. flutter analyze clean; project compiles.
4. Verify PART A parity: produce a checklist mapping EACH required detection
   (root, emulator, debug, debugger, ADB, signature x2-hash, package, installer-source-flag,
   Frida, Xposed, Substrate) to the code that implements it. Flag any you couldn't cover.
5. Verify PART B: confirm probe is authoritative, neutral endpoints only, captive-portal
   handled, three triggers wired, no timer, dialog non-dismissible + cross-route +
   resume-surviving + single-instance.
6. Confirm leak-safety: every subscription/observer disposed.
7. Report what changed, integration points, platform-specific branches, and chosen 204 endpoints.