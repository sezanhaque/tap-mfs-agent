import 'dart:async';

import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';
import 'package:agentapp/src/core/receipt/bloc/receipt_download_bloc.dart';
import 'package:agentapp/src/core/receipt/bloc/receipt_download_event.dart';
import 'package:agentapp/src/core/receipt/bloc/receipt_download_state.dart';
import 'package:agentapp/src/core/receipt/domain/receipt_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

const _request = ReceiptRequest(transactionId: 'X1', transactionType: 'T');
const _data = ReceiptData(sections: []);

class _FakeRepository implements ReceiptRepository {
  _FakeRepository(this._answer);

  final Future<ApiResult<ReceiptData>> Function() _answer;
  final requests = <ReceiptRequest>[];

  @override
  Future<ApiResult<ReceiptData>> load(ReceiptRequest request) {
    requests.add(request);
    return _answer();
  }
}

void main() {
  late _FakeRepository repo;

  blocTest<ReceiptDownloadBloc, ReceiptDownloadState>(
    'emits Loading then Loaded with the request and data',
    setUp: () => repo = _FakeRepository(() async => const ApiSuccess(_data)),
    build: () => ReceiptDownloadBloc(repo),
    act: (bloc) => bloc.add(const ReceiptRequested(_request)),
    expect: () => [
      const ReceiptLoading(),
      const ReceiptLoaded(_request, _data),
    ],
    verify: (_) => expect(repo.requests, [_request]),
  );

  blocTest<ReceiptDownloadBloc, ReceiptDownloadState>(
    'emits Failed with the message on failure',
    setUp: () => repo = _FakeRepository(
      () async => const ApiFailure(message: 'boom', statusCode: 500),
    ),
    build: () => ReceiptDownloadBloc(repo),
    act: (bloc) => bloc.add(const ReceiptRequested(_request)),
    expect: () => [
      const ReceiptLoading(),
      const ReceiptFailed(message: 'boom'),
    ],
  );

  for (final status in [406, 409]) {
    blocTest<ReceiptDownloadBloc, ReceiptDownloadState>(
      '$status sets handledElsewhere',
      setUp: () => repo = _FakeRepository(
        () async => ApiFailure(message: 'x', statusCode: status),
      ),
      build: () => ReceiptDownloadBloc(repo),
      act: (bloc) => bloc.add(const ReceiptRequested(_request)),
      expect: () => [
        const ReceiptLoading(),
        const ReceiptFailed(message: 'x', handledElsewhere: true),
      ],
    );
  }

  blocTest<ReceiptDownloadBloc, ReceiptDownloadState>(
    'a throwing repository ends in Failed with no message',
    setUp: () => repo = _FakeRepository(() async => throw StateError('x')),
    build: () => ReceiptDownloadBloc(repo),
    act: (bloc) => bloc.add(const ReceiptRequested(_request)),
    expect: () => [const ReceiptLoading(), const ReceiptFailed()],
  );

  for (final id in ['', '   ', '\t\n']) {
    blocTest<ReceiptDownloadBloc, ReceiptDownloadState>(
      'blank id ${id.codeUnits} never reaches the repository',
      setUp: () => repo = _FakeRepository(() async => const ApiSuccess(_data)),
      build: () => ReceiptDownloadBloc(repo),
      act: (bloc) => bloc.add(
        ReceiptRequested(
          ReceiptRequest(transactionId: id, transactionType: 'T'),
        ),
      ),
      expect: () => <ReceiptDownloadState>[],
      verify: (_) => expect(repo.requests, isEmpty),
    );
  }

  blocTest<ReceiptDownloadBloc, ReceiptDownloadState>(
    'sends the id untouched, padding included',
    setUp: () => repo = _FakeRepository(() async => const ApiSuccess(_data)),
    build: () => ReceiptDownloadBloc(repo),
    act: (bloc) => bloc.add(
      const ReceiptRequested(
        ReceiptRequest(transactionId: ' X1 ', transactionType: 'T'),
      ),
    ),
    verify: (_) => expect(repo.requests.single.transactionId, ' X1 '),
  );

  group('concurrency', () {
    late Completer<ApiResult<ReceiptData>> gate;

    blocTest<ReceiptDownloadBloc, ReceiptDownloadState>(
      'two rapid events make one call',
      setUp: () {
        gate = Completer();
        repo = _FakeRepository(() => gate.future);
      },
      build: () => ReceiptDownloadBloc(repo),
      act: (bloc) async {
        bloc
          ..add(const ReceiptRequested(_request))
          ..add(const ReceiptRequested(_request));
        await Future<void>.delayed(Duration.zero);
        gate.complete(const ApiSuccess(_data));
      },
      expect: () => [
        const ReceiptLoading(),
        const ReceiptLoaded(_request, _data),
      ],
      verify: (_) => expect(repo.requests, hasLength(1)),
    );

    blocTest<ReceiptDownloadBloc, ReceiptDownloadState>(
      'a new event works after the first completes, Loading between repeats',
      setUp: () => repo = _FakeRepository(() async => const ApiSuccess(_data)),
      build: () => ReceiptDownloadBloc(repo),
      act: (bloc) async {
        bloc.add(const ReceiptRequested(_request));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ReceiptRequested(_request));
      },
      expect: () => [
        const ReceiptLoading(),
        const ReceiptLoaded(_request, _data),
        const ReceiptLoading(),
        const ReceiptLoaded(_request, _data),
      ],
      verify: (_) => expect(repo.requests, hasLength(2)),
    );

    blocTest<ReceiptDownloadBloc, ReceiptDownloadState>(
      'closing mid-load does not throw',
      setUp: () {
        gate = Completer();
        repo = _FakeRepository(() => gate.future);
      },
      build: () => ReceiptDownloadBloc(repo),
      act: (bloc) async {
        bloc.add(const ReceiptRequested(_request));
        await Future<void>.delayed(Duration.zero);
        await bloc.close();
        gate.complete(const ApiSuccess(_data));
      },
      expect: () => [const ReceiptLoading()],
    );
  });
}
