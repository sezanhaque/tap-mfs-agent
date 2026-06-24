import 'entities.dart';

/// Contract for evaluating device security. Implemented in the data layer.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
abstract class SecurityRepository {
  /// Runs all native detectors and returns the aggregate status.
  Future<SecurityStatus> evaluate();
}
