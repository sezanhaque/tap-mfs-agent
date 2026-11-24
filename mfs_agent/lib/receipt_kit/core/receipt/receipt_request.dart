import 'package:equatable/equatable.dart';

/// What identifies one receipt: the transaction ID and the transaction type
/// **as the mini statement displayed it** (`"Fund Transfer To Bank"`). The
/// type is sent to the server unchanged — no trimming, no case change, no
/// mapping — because the server keys its receipt templates on that string.
final class ReceiptRequest extends Equatable {
  const ReceiptRequest({
    required this.transactionId,
    required this.transactionType,
  });

  final String transactionId;
  final String transactionType;

  /// Cache key. Receipts are immutable, so the same pair always yields the
  /// same paper.
  String get cacheKey => '$transactionId|$transactionType';

  @override
  List<Object?> get props => [transactionId, transactionType];
}
