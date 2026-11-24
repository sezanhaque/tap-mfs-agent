import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';

/// Loads one receipt. Never throws: every failure is an [ApiFailure] whose
/// message is ready to show.
abstract interface class ReceiptRepository {
  Future<ApiResult<ReceiptData>> load(ReceiptRequest request);
}
