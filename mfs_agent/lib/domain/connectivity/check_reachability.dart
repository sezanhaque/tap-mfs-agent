import 'reachability_repository.dart';

/// Use case: actively probe whether the device has real internet access.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class CheckReachability {
  final ReachabilityRepository _repository;

  const CheckReachability(this._repository);

  Future<bool> call() => _repository.isReachable();
}
