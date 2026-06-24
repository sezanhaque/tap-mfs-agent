import '../../domain/security/entities.dart';
import '../../domain/security/security_repository.dart';
import 'security_data_source.dart';

/// Maps the native flag map into a domain [SecurityStatus], classifying each
/// fired threat by severity.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class SecurityRepositoryImpl implements SecurityRepository {
  final SecurityDataSource _dataSource;

  const SecurityRepositoryImpl(this._dataSource);

  @override
  Future<SecurityStatus> evaluate() async {
    final raw = await _dataSource.evaluate();

    final flags = <SecurityThreat, bool>{};
    final findings = <SecurityFinding>[];

    for (final threat in SecurityThreat.values) {
      final fired = raw[threat.nativeKey] ?? false;
      flags[threat] = fired;
      if (fired) findings.add(SecurityFinding(threat, threat.severity));
    }

    return SecurityStatus(flags: flags, findings: findings);
  }
}
