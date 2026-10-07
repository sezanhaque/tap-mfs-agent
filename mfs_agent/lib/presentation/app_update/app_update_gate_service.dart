import 'package:get/get.dart';

/// What the app-update gate is blocking the app for.
sealed class AppUpdateGate {
  const AppUpdateGate();
}

/// Installed version is below `forceUpdateVersion` or blacklisted.
class ForceUpdateGate extends AppUpdateGate {
  /// Store link from the server config; may be empty.
  final String? link;

  const ForceUpdateGate(this.link);
}

/// Server reports the service is unavailable.
class MaintenanceGate extends AppUpdateGate {
  /// Server message already resolved for the current language.
  final String message;

  const MaintenanceGate(this.message);
}

/// Permanent service that owns the force update / maintenance gate state. The
/// gate UI is hosted by `GateHost` as an overlay above the Navigator, so it
/// survives navigation; `SplashController` decides when to raise it.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class AppUpdateGateService extends GetxService {
  /// Current gate, observed by `GateHost`. Null while the app is usable.
  final Rxn<AppUpdateGate> gate = Rxn<AppUpdateGate>();

  bool get isGated => gate.value != null;

  void show(AppUpdateGate value) => gate.value = value;
}
