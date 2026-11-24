import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';
import 'package:equatable/equatable.dart';

sealed class ReceiptDownloadState extends Equatable {
  const ReceiptDownloadState();

  @override
  List<Object?> get props => const [];
}

final class ReceiptIdle extends ReceiptDownloadState {
  const ReceiptIdle();
}

final class ReceiptLoading extends ReceiptDownloadState {
  const ReceiptLoading();
}

final class ReceiptLoaded extends ReceiptDownloadState {
  const ReceiptLoaded(this.request, this.data);

  final ReceiptRequest request;
  final ReceiptData data;

  @override
  List<Object?> get props => [request, data];
}

/// [message] `null` means the UI shows its own generic text.
/// [handledElsewhere] (406/409) means another flow already reports it.
final class ReceiptFailed extends ReceiptDownloadState {
  const ReceiptFailed({this.message, this.handledElsewhere = false});

  final String? message;
  final bool handledElsewhere;

  @override
  List<Object?> get props => [message, handledElsewhere];
}
