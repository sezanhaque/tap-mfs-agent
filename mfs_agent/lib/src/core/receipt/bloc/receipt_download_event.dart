import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';
import 'package:equatable/equatable.dart';

sealed class ReceiptDownloadEvent extends Equatable {
  const ReceiptDownloadEvent();

  @override
  List<Object?> get props => const [];
}

/// Load a receipt. Dropped while a load runs (`droppable()`).
final class ReceiptRequested extends ReceiptDownloadEvent {
  const ReceiptRequested(this.request);

  final ReceiptRequest request;

  @override
  List<Object?> get props => [request];
}
