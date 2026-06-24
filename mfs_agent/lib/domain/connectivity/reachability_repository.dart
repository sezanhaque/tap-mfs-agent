/// A coarse connectivity-change signal. Used only as a trigger to fire a probe;
/// never treated as authoritative for "has internet". [vpn] is surfaced so the
/// presentation layer can show the VPN dialog.
class ConnectivitySignal {
  /// True when at least one network transport is present (wifi/cellular/etc).
  final bool hasTransport;

  /// True when a VPN transport is active.
  final bool vpn;

  const ConnectivitySignal({required this.hasTransport, required this.vpn});
}

/// Contract for the connectivity layer.
///
/// - [triggers] emits coarse OS connectivity-change events (TRIGGER only).
/// - [isReachable] is the AUTHORITY: an active probe to neutral endpoints.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
abstract class ReachabilityRepository {
  /// Coarse connectivity-change events from the platform.
  Stream<ConnectivitySignal> triggers();

  /// Current connectivity snapshot (no probe).
  Future<ConnectivitySignal> currentSignal();

  /// Active reachability probe. True only on a confirmed 2xx from a neutral
  /// captive-portal-detection endpoint.
  Future<bool> isReachable();

  /// Release platform resources (connectivity listener).
  void dispose();
}
