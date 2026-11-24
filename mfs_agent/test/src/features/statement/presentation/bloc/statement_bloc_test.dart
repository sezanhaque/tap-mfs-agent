import 'dart:async';

import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/src/features/statement/domain/repositories/statement_repository.dart';
import 'package:agentapp/src/features/statement/presentation/bloc/statement_bloc.dart';
import 'package:agentapp/src/features/statement/presentation/bloc/statement_event.dart';
import 'package:agentapp/src/features/statement/presentation/bloc/statement_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

const _row = StatementItem(
  transactionType: 'T',
  receiverName: 'R',
  receiverNumber: '01',
  amount: 10,
  transactionDate: '2024-01-01',
  txCode: 'X1',
  actionType: 'CREDIT',
);

class _FakeRepository implements StatementRepository {
  _FakeRepository(this._answers);

  /// Answers in call order; the last one repeats.
  final List<Future<ApiResult<List<StatementItem>>> Function()> _answers;
  int calls = 0;

  @override
  Future<ApiResult<List<StatementItem>>> getMiniStatement() {
    final i = calls++;
    return _answers[i < _answers.length ? i : _answers.length - 1]();
  }
}

void main() {
  late _FakeRepository repo;

  blocTest<StatementBloc, StatementState>(
    'first load emits loading then the rows, loaded',
    setUp: () => repo = _FakeRepository([
      () async => const ApiSuccess([_row]),
    ]),
    build: () => StatementBloc(repo),
    act: (bloc) => bloc.add(const StatementRequested()),
    expect: () => [
      const StatementState(loading: true),
      const StatementState(items: [_row], loaded: true),
    ],
  );

  blocTest<StatementBloc, StatementState>(
    'an empty statement is loaded with no rows',
    setUp: () => repo = _FakeRepository([() async => const ApiSuccess([])]),
    build: () => StatementBloc(repo),
    act: (bloc) => bloc.add(const StatementRequested()),
    expect: () => [
      const StatementState(loading: true),
      const StatementState(loaded: true),
    ],
  );

  blocTest<StatementBloc, StatementState>(
    'a failure reports its message and is not loaded',
    setUp: () => repo = _FakeRepository([
      () async => const ApiFailure(message: 'boom', statusCode: 500),
    ]),
    build: () => StatementBloc(repo),
    act: (bloc) => bloc.add(const StatementRequested()),
    expect: () => [
      const StatementState(loading: true),
      const StatementState(error: 'boom'),
    ],
  );

  blocTest<StatementBloc, StatementState>(
    'a refresh keeps the rows on screen while it runs',
    setUp: () => repo = _FakeRepository([
      () async => const ApiSuccess([_row]),
      () async => const ApiSuccess([]),
    ]),
    build: () => StatementBloc(repo),
    act: (bloc) async {
      bloc.add(const StatementRequested());
      await bloc.stream.firstWhere((s) => s.loaded);
      bloc.add(const StatementRequested());
    },
    skip: 2,
    expect: () => [
      const StatementState(loading: true, items: [_row], loaded: true),
      const StatementState(loaded: true),
    ],
  );

  blocTest<StatementBloc, StatementState>(
    'a failed refresh keeps the rows and reports the error',
    setUp: () => repo = _FakeRepository([
      () async => const ApiSuccess([_row]),
      () async => const ApiFailure(message: 'boom', statusCode: 500),
    ]),
    build: () => StatementBloc(repo),
    act: (bloc) async {
      bloc.add(const StatementRequested());
      await bloc.stream.firstWhere((s) => s.loaded);
      bloc.add(const StatementRequested());
    },
    skip: 2,
    expect: () => [
      const StatementState(loading: true, items: [_row], loaded: true),
      const StatementState(items: [_row], loaded: true, error: 'boom'),
    ],
  );

  blocTest<StatementBloc, StatementState>(
    'a retry clears the error when it starts, then loads',
    setUp: () => repo = _FakeRepository([
      () async => const ApiFailure(message: 'boom', statusCode: 500),
      () async => const ApiSuccess([_row]),
    ]),
    build: () => StatementBloc(repo),
    act: (bloc) async {
      bloc.add(const StatementRequested());
      await bloc.stream.firstWhere((s) => s.error != null);
      bloc.add(const StatementRequested());
    },
    skip: 2,
    expect: () => [
      const StatementState(loading: true),
      const StatementState(items: [_row], loaded: true),
    ],
  );

  for (final status in [406, 409]) {
    blocTest<StatementBloc, StatementState>(
      '$status reports no error',
      setUp: () => repo = _FakeRepository([
        () async => ApiFailure(message: 'x', statusCode: status),
      ]),
      build: () => StatementBloc(repo),
      act: (bloc) => bloc.add(const StatementRequested()),
      expect: () => [
        const StatementState(loading: true),
        const StatementState(),
      ],
    );
  }

  blocTest<StatementBloc, StatementState>(
    'a blank failure message means the generic text',
    setUp: () => repo = _FakeRepository([
      () async => const ApiFailure(message: '  ', statusCode: 500),
    ]),
    build: () => StatementBloc(repo),
    act: (bloc) => bloc.add(const StatementRequested()),
    expect: () => [
      const StatementState(loading: true),
      const StatementState(error: ''),
    ],
  );

  blocTest<StatementBloc, StatementState>(
    'a throwing repository ends loading with the generic text',
    setUp: () => repo = _FakeRepository([() async => throw StateError('x')]),
    build: () => StatementBloc(repo),
    act: (bloc) => bloc.add(const StatementRequested()),
    expect: () => [
      const StatementState(loading: true),
      const StatementState(error: ''),
    ],
  );

  blocTest<StatementBloc, StatementState>(
    'rapid requests while one runs make one call',
    setUp: () {
      final gate = Completer<ApiResult<List<StatementItem>>>();
      repo = _FakeRepository([() => gate.future]);
      Future<void>.delayed(
        const Duration(milliseconds: 20),
        () => gate.complete(const ApiSuccess([_row])),
      );
    },
    build: () => StatementBloc(repo),
    act: (bloc) => bloc
      ..add(const StatementRequested())
      ..add(const StatementRequested())
      ..add(const StatementRequested()),
    wait: const Duration(milliseconds: 40),
    expect: () => [
      const StatementState(loading: true),
      const StatementState(items: [_row], loaded: true),
    ],
    verify: (_) => expect(repo.calls, 1),
  );

  test('emits nothing after close', () async {
    final gate = Completer<ApiResult<List<StatementItem>>>();
    repo = _FakeRepository([() => gate.future]);
    final bloc = StatementBloc(repo);
    final seen = <StatementState>[];
    bloc.stream.listen(seen.add);
    bloc.add(const StatementRequested());
    await Future<void>.delayed(Duration.zero);
    await bloc.close();
    gate.complete(const ApiSuccess([_row]));
    await Future<void>.delayed(Duration.zero);
    expect(seen, [const StatementState(loading: true)]);
  });
}
