import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';
import 'package:agentapp/src/core/receipt/domain/receipt_repository.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'receipt_download_event.dart';
import 'receipt_download_state.dart';

/// Loads one receipt at a time. A second request while one runs is dropped,
/// and `ReceiptLoading` always separates two results so a listener fires for
/// a repeated one.
class ReceiptDownloadBloc
    extends Bloc<ReceiptDownloadEvent, ReceiptDownloadState> {
  ReceiptDownloadBloc(this._repository) : super(const ReceiptIdle()) {
    on<ReceiptRequested>(_onRequested, transformer: droppable());
  }

  final ReceiptRepository _repository;

  Future<void> _onRequested(
    ReceiptRequested event,
    Emitter<ReceiptDownloadState> emit,
  ) async {
    if (event.request.transactionId.trim().isEmpty) return;
    emit(const ReceiptLoading());
    final ApiResult<ReceiptData> result;
    try {
      result = await _repository.load(event.request);
    } catch (_) {
      // The repository contract is "never throws"; this keeps a broken one
      // from leaving the UI in Loading.
      if (!emit.isDone) emit(const ReceiptFailed());
      return;
    }
    if (emit.isDone) return;
    switch (result) {
      case ApiSuccess(:final data):
        emit(ReceiptLoaded(event.request, data));
      case ApiFailure(:final message, :final isHandledElsewhere):
        emit(
          ReceiptFailed(message: message, handledElsewhere: isHandledElsewhere),
        );
    }
  }
}
