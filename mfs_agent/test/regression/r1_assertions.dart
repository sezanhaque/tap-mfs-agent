import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// One transport write. [chunkSize]/[chunkDelay] are set by the new transport
/// (it splits and paces the write itself); the old plugin gives neither.
class RecordedWrite {
  final Uint8List bytes;
  final int? chunkSize;
  final Duration? chunkDelay;

  const RecordedWrite(this.bytes, {this.chunkSize, this.chunkDelay});
}

/// A whole print job as seen at the transport boundary.
class RecordedJob {
  /// Transport calls in order, e.g. 'connect', 'write', 'disconnect'.
  final List<String> calls;
  final List<RecordedWrite> writes;

  RecordedJob({List<String>? calls, List<RecordedWrite>? writes})
    : calls = calls ?? <String>[],
      writes = writes ?? <RecordedWrite>[];
}

/// R1: a receipt must reach the printer complete. Fails with a reason per rule.
void expectFullReceiptDelivery(RecordedJob job, {int maxChunk = 512}) {
  // (a) paced pieces no larger than maxChunk.
  for (int i = 0; i < job.writes.length; i++) {
    final RecordedWrite w = job.writes[i];
    if (w.chunkSize != null || w.chunkDelay != null) {
      expect(
        w.chunkSize != null && w.chunkSize! <= maxChunk,
        isTrue,
        reason: 'write #$i: chunkSize ${w.chunkSize} must be <= $maxChunk',
      );
      expect(
        w.chunkDelay != null && w.chunkDelay! > Duration.zero,
        isTrue,
        reason: 'write #$i: chunkDelay ${w.chunkDelay} must be > 0',
      );
    } else {
      expect(
        w.bytes.length <= maxChunk,
        isTrue,
        reason:
            'write #$i: raw write of ${w.bytes.length} bytes exceeds $maxChunk '
            'with no chunking/pacing (printer buffer overruns and truncates)',
      );
    }
  }

  // (b) tail: ESC 2, then at least 3 LF, nothing else.
  final List<int> all = <int>[for (final w in job.writes) ...w.bytes];
  int lf = 0;
  while (lf < all.length && all[all.length - 1 - lf] == 0x0A) {
    lf++;
  }
  final int escAt = all.length - lf - 2;
  final bool tailOk =
      lf >= 3 && escAt >= 0 && all[escAt] == 0x1B && all[escAt + 1] == 0x32;
  expect(
    tailOk,
    isTrue,
    reason:
        'job must end with ESC 2 then >= 3 LF and nothing else; found $lf '
        'trailing LF, last 8 bytes: '
        '${all.skip(all.length < 8 ? 0 : all.length - 8).map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')}',
  );

  // (c) a single connection spans all writes; disconnect only at the end.
  final int firstWrite = job.calls.indexOf('write');
  final int lastWrite = job.calls.lastIndexOf('write');
  final int lastDisc = job.calls.lastIndexOf('disconnect');
  expect(lastWrite >= 0, isTrue, reason: 'no write recorded');
  expect(
    lastDisc > lastWrite,
    isTrue,
    reason: 'last disconnect must come after the last write: ${job.calls}',
  );
  for (int i = firstWrite; i <= lastWrite; i++) {
    expect(
      job.calls[i] != 'disconnect',
      isTrue,
      reason: 'disconnect between first and last write: ${job.calls}',
    );
  }
}
