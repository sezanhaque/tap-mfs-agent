/// Arbitrates priority between the security gate and the no-internet gate.
///
/// The security gate always wins: while it is active, the no-internet gate must
/// not stack on top of it. Ports the Customer App's `GateCoordinator`.
///
/// A plain singleton (not a GetxService) so both gate services can read/write it
/// without circular DI.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class GateCoordinator {
  GateCoordinator._();

  static final GateCoordinator instance = GateCoordinator._();

  bool _securityActive = false;
  bool _internetActive = false;

  void setSecurityActive(bool active) => _securityActive = active;
  void setInternetActive(bool active) => _internetActive = active;

  bool get isSecurityActive => _securityActive;
  bool get isAnyGateActive => _securityActive || _internetActive;
}
