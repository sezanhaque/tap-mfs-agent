import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';

/// Loads the mini statement. Never throws: every failure is an [ApiFailure]
/// whose message is ready to show.
abstract interface class StatementRepository {
  Future<ApiResult<List<StatementItem>>> getMiniStatement();
}
