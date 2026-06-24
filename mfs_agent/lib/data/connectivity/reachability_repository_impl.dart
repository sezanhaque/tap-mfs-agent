import 'package:connectivity_plus/connectivity_plus.dart';

import '../../domain/connectivity/reachability_repository.dart';
import 'reachability_probe.dart';

/// Connectivity data source.
///
/// Uses `connectivity_plus` for coarse change events (TRIGGER only) and
/// [ReachabilityProbe] as the authoritative internet check. Holds the single
/// connectivity listener for the app.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class ReachabilityRepositoryImpl implements ReachabilityRepository {
  final Connectivity _connectivity;
  final ReachabilityProbe _probe;

  ReachabilityRepositoryImpl({
    Connectivity? connectivity,
    ReachabilityProbe probe = const ReachabilityProbe(),
  })  : _connectivity = connectivity ?? Connectivity(),
        _probe = probe;

  @override
  Stream<ConnectivitySignal> triggers() =>
      _connectivity.onConnectivityChanged.map(_toSignal);

  @override
  Future<ConnectivitySignal> currentSignal() async =>
      _toSignal(await _connectivity.checkConnectivity());

  @override
  Future<bool> isReachable() => _probe.isReachable();

  @override
  void dispose() {
    // Connectivity has no explicit close; subscriptions are owned by callers.
  }

  ConnectivitySignal _toSignal(List<ConnectivityResult> results) {
    final hasTransport =
        results.isNotEmpty && !results.contains(ConnectivityResult.none);
    final vpn = results.contains(ConnectivityResult.vpn);
    return ConnectivitySignal(hasTransport: hasTransport, vpn: vpn);
  }
}
