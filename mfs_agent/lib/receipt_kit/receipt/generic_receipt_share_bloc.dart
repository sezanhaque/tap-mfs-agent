import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/receipt/generic_receipt.dart';
import 'app_receipt_ports.dart';
import 'receipt_dialog_cubit.dart';

/// Share [receipt] as a picture. [fileNameBase] may hold a transaction ID, so
/// anything a file name cannot hold is replaced; [origin] anchors the iPad
/// popover.
final class GenericReceiptShareRequested {
  const GenericReceiptShareRequested({
    required this.receipt,
    required this.fileNameBase,
    this.text,
    this.origin,
  });

  final GenericReceipt receipt;
  final String fileNameBase;
  final String? text;
  final Rect? origin;
}

final class GenericReceiptShareState {
  const GenericReceiptShareState({this.busy = false});

  final bool busy;
}

/// Captures the generic receipt and opens the share sheet, one share at a
/// time (a request while one runs is dropped). A failure shows
/// `failedMessage`; a shared or dismissed sheet is silent. Closing the bloc
/// mid-share ends it without a message.
class GenericReceiptShareBloc
    extends Bloc<GenericReceiptShareRequested, GenericReceiptShareState> {
  GenericReceiptShareBloc({
    required this.capture,
    required this.ports,
    required this.failedMessage,
    this.clock = DateTime.now,
  }) : super(const GenericReceiptShareState()) {
    on<GenericReceiptShareRequested>(_onRequested, transformer: droppable());
  }

  final Future<Uint8List?> Function(GenericReceipt receipt) capture;
  final ReceiptPorts ports;
  final String Function() failedMessage;
  final DateTime Function() clock;

  Future<void> _onRequested(
    GenericReceiptShareRequested event,
    Emitter<GenericReceiptShareState> emit,
  ) async {
    emit(const GenericReceiptShareState(busy: true));
    var shared = false;
    try {
      final png = await capture(event.receipt);
      if (png != null && !isClosed) {
        final name = event.fileNameBase.replaceAll(
          RegExp('[^A-Za-z0-9_-]'),
          '_',
        );
        final outcome = await ports.shareImage(
          png,
          fileName: '${name}_${ReceiptDialogCubit.formatStamp(clock())}',
          text: event.text,
          origin: event.origin,
        );
        shared = outcome == ReceiptExportOutcome.success;
      }
    } catch (_) {
      // Reported below, like a null capture or a failed outcome.
    }
    if (isClosed || emit.isDone) return;
    if (!shared) {
      ports.showMessage(failedMessage(), kind: ReceiptMessageKind.failure);
    }
    emit(const GenericReceiptShareState());
  }
}
