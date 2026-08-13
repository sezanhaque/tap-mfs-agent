/// Domain entities for device-security evaluation.
///
/// Pure Dart — no Flutter or plugin imports. Mirrors the threat model of the
/// Kotlin TAP Customer App.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
library;

/// A distinct device-security threat the app can detect.
enum SecurityThreat {
  root,
  emulator,
  debugBuild,
  debuggerAttached,
  adbEnabled,
  tamper,
  hook,
  // accessibility,
}

/// Severity tier that decides how the startup gate reacts.
///
/// [blocking] — non-dismissible, no path forward; the app stays gated.
/// [recoverable] — the user can fix the issue and retry (re-evaluate).
enum ThreatSeverity { blocking, recoverable }

extension SecurityThreatSeverity on SecurityThreat {
  /// Severity classification. [SecurityThreat.adbEnabled] and
  /// [SecurityThreat.accessibility] are recoverable (the user can turn the
  /// setting/service off and retry); everything else hard-blocks. Mirrors the
  /// Customer App's BLOCKING vs RECOVERABLE tiers.
  ThreatSeverity get severity {
    switch (this) {
      case SecurityThreat.adbEnabled:
      // case SecurityThreat.accessibility:
      //   return ThreatSeverity.recoverable;
      case SecurityThreat.root:
      case SecurityThreat.emulator:
      case SecurityThreat.debugBuild:
      case SecurityThreat.debuggerAttached:
      case SecurityThreat.tamper:
      case SecurityThreat.hook:
        return ThreatSeverity.blocking;
    }
  }

  /// Stable key matching the native `evaluateSecurity` map.
  String get nativeKey {
    switch (this) {
      case SecurityThreat.root:
        return 'isRooted';
      case SecurityThreat.emulator:
        return 'isEmulator';
      case SecurityThreat.debugBuild:
        return 'isDebugBuild';
      case SecurityThreat.debuggerAttached:
        return 'isDebuggerAttached';
      case SecurityThreat.adbEnabled:
        return 'isAdbEnabled';
      case SecurityThreat.tamper:
        return 'isTampered';
      case SecurityThreat.hook:
        return 'isHooked';
      // case SecurityThreat.accessibility:
      //   return 'isAccessibilityAbuse';
    }
  }
}

/// A single detected threat plus its severity.
class SecurityFinding {
  final SecurityThreat threat;
  final ThreatSeverity severity;

  const SecurityFinding(this.threat, this.severity);
}

/// Aggregate result of a device-security evaluation.
class SecurityStatus {
  /// Per-threat raw detection flags.
  final Map<SecurityThreat, bool> flags;

  /// Threats that fired, with severity. Empty when secure.
  final List<SecurityFinding> findings;

  const SecurityStatus({required this.flags, required this.findings});

  /// A clean device with no findings.
  factory SecurityStatus.secure() =>
      const SecurityStatus(flags: {}, findings: []);

  /// True when no threat was detected.
  bool get isSecure => findings.isEmpty;

  /// True when at least one blocking threat fired.
  bool get hasBlocking =>
      findings.any((f) => f.severity == ThreatSeverity.blocking);

  /// Findings to show: blocking ones win and hide recoverable ones; otherwise
  /// the recoverable findings.
  List<SecurityFinding> get visibleFindings {
    final blocking =
        findings.where((f) => f.severity == ThreatSeverity.blocking).toList();
    return blocking.isNotEmpty ? blocking : findings;
  }
}
