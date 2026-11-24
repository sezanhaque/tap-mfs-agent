import 'dart:async';

import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/receipt_kit/ui/kit_error_state.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/src/features/statement/domain/repositories/statement_repository.dart';
import 'package:agentapp/src/features/statement/presentation/screens/statement_screen.dart';
import 'package:agentapp/src/features/statement/presentation/widgets/mini_statement_tile.dart';
import 'package:agentapp/src/features/statement/presentation/widgets/statement_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../statement_test_app.dart';

typedef _Result = ApiResult<List<StatementItem>>;

class _Repository implements StatementRepository {
  _Repository(this._answers);

  /// Answers in call order; the last one repeats.
  final List<Future<_Result> Function()> _answers;
  int calls = 0;

  @override
  Future<_Result> getMiniStatement() {
    final i = calls++;
    return _answers[i < _answers.length ? i : _answers.length - 1]();
  }
}

void main() {
  final rows = [
    statementItem(txCode: 'TX1'),
    statementItem(txCode: 'TX2', type: 'NAGAD'),
  ];

  tearDown(Get.reset);

  Future<_Repository> pump(
    WidgetTester tester,
    List<Future<_Result> Function()> answers, {
    Size size = const Size(400, 800),
    double textScale = 1,
  }) async {
    final repo = _Repository(answers);
    Get.put<StatementRepository>(repo);
    await pumpStatementApp(
      tester,
      const StatementScreen(),
      size: size,
      textScale: textScale,
    );
    return repo;
  }

  // Outlives the message timer (3 s) so none is left pending.
  Future<void> letMessageGo(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 4));

  testWidgets('fetches on entry: a spinner, then the rows', (tester) async {
    final answer = Completer<_Result>();
    final repo = await pump(tester, [() => answer.future]);
    await tester.pump();

    expect(repo.calls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    answer.complete(ApiSuccess(rows));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(MiniStatementTile), findsNWidgets(2));
    expect(find.text('Statements'), findsOneWidget);
  });

  testWidgets('an error shows its message; Try again fetches once more', (
    tester,
  ) async {
    final repo = await pump(tester, [
      () async => const ApiFailure(message: 'Server busy', statusCode: 500),
      () async => ApiSuccess(rows),
    ]);
    await tester.pump();

    expect(find.byType(KitErrorState), findsOneWidget);
    expect(find.text('Server busy'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();

    expect(repo.calls, 2);
    expect(find.byType(KitErrorState), findsNothing);
    expect(find.byType(MiniStatementTile), findsNWidgets(2));
  });

  testWidgets('a long error keeps clear of the screen edges', (tester) async {
    final message = 'Server busy ' * 20;
    await pump(tester, [() async => ApiFailure(message: message)]);
    await tester.pump();

    final text = tester.getRect(find.textContaining('Server busy'));
    expect(text.left, greaterThanOrEqualTo(16));
    expect(text.right, lessThanOrEqualTo(400 - 16));
  });

  testWidgets('a blank error message shows something_went_wrong', (
    tester,
  ) async {
    await pump(tester, [() async => const ApiFailure(message: ' ')]);
    await tester.pump();

    expect(find.text('Something Went Wrong'), findsOneWidget);
  });

  testWidgets('a 406 shows nothing: no spinner, error or rows', (tester) async {
    await pump(tester, [
      () async => const ApiFailure(message: 'Hidden', statusCode: 406),
    ]);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(KitErrorState), findsNothing);
    expect(find.byType(MiniStatementTile), findsNothing);
    expect(find.text('No statement found'), findsNothing);
  });

  testWidgets('an empty statement says so and can still be pulled', (
    tester,
  ) async {
    final repo = await pump(tester, [
      () async => const ApiSuccess([]),
      () async => ApiSuccess(rows),
    ]);
    await tester.pump();

    expect(find.text('No statement found'), findsOneWidget);

    await tester.fling(
      find.text('No statement found'),
      const Offset(0, 400),
      1000,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(repo.calls, 2);
    expect(find.byType(MiniStatementTile), findsNWidgets(2));
  });

  testWidgets('the rows stay while a refresh runs', (tester) async {
    final second = Completer<_Result>();
    final repo = await pump(tester, [
      () async => ApiSuccess(rows),
      () => second.future,
    ]);
    await tester.pump();

    await tester.fling(
      find.byType(MiniStatementTile).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(repo.calls, 2);
    expect(find.byType(MiniStatementTile), findsNWidgets(2));

    second.complete(ApiSuccess([statementItem(txCode: 'TX3')]));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(MiniStatementTile), findsOneWidget);
  });

  testWidgets('a failed refresh keeps the rows and shows the error above', (
    tester,
  ) async {
    await pump(tester, [
      () async => ApiSuccess(rows),
      () async => const ApiFailure(message: 'Server busy', statusCode: 500),
    ]);
    await tester.pump();

    await tester.fling(
      find.byType(MiniStatementTile).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(KitErrorState), findsNothing);
    expect(find.byType(MiniStatementTile), findsNWidgets(2));
    expect(find.text('Server busy'), findsOneWidget);
    await letMessageGo(tester);
  });

  testWidgets('tapping a row opens its detail sheet', (tester) async {
    await pump(tester, [() async => ApiSuccess(rows)]);
    await tester.pump();

    await tester.tap(find.text('Txn No: TX2'));
    await tester.pumpAndSettle();

    expect(find.byType(StatementDetailSheet), findsOneWidget);
    expect(find.text('NAGAD'), findsWidgets);
    expect(find.text('Share'), findsOneWidget);
  });

  testWidgets('a narrow screen at 2x text does not overflow', (tester) async {
    await pump(
      tester,
      [() async => ApiSuccess(rows)],
      size: const Size(320, 640),
      textScale: 2,
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(MiniStatementTile), findsWidgets);
  });
}
