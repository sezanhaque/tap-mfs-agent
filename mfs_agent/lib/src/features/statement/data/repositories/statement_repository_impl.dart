import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/helper/api_utils.dart';
import 'package:agentapp/src/features/statement/data/models/statement_item_model.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/src/features/statement/domain/repositories/statement_repository.dart';
import 'package:agentapp/util/app_constants.dart';

class StatementRepositoryImpl implements StatementRepository {
  const StatementRepositoryImpl(this._apiClient, {required this.isListed});

  final ApiClient _apiClient;

  /// Decides `isDownloadable` for rows the server sent no flag for.
  final bool Function(String transactionType) isListed;

  /// No manual headers: `AuthHeaderInterceptor` sets them.
  @override
  Future<ApiResult<List<StatementItem>>> getMiniStatement() async {
    final response = await _apiClient.postData(AppConstants.MINI_STATEMENT, {});
    // A throw in the decoder (a malformed body, [isListed]) becomes a failure.
    return ApiUtils.decodeObject(response, (map) {
      final rows = map['statement'];
      if (rows == null) return const <StatementItem>[];
      if (rows is! List) throw const FormatException('statement is not a list');
      return [
        for (final row in rows)
          if (ApiUtils.asMap(row) case final json?)
            StatementItemModel.fromJson(json).toEntity(isListed),
      ];
    });
  }
}
