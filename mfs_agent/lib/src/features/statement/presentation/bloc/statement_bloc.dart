import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/src/features/statement/domain/repositories/statement_repository.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'statement_event.dart';
import 'statement_state.dart';

/// Loads the mini statement. Rows stay on screen while a refresh runs or fails.
class StatementBloc extends Bloc<StatementEvent, StatementState> {
  StatementBloc(this._repository) : super(const StatementState()) {
    on<StatementRequested>(_onRequested, transformer: droppable());
  }

  final StatementRepository _repository;

  Future<void> _onRequested(
    StatementRequested event,
    Emitter<StatementState> emit,
  ) async {
    emit(
      StatementState(loading: true, items: state.items, loaded: state.loaded),
    );
    // Failures keep the rows and `loaded` of the last good fetch.
    StatementState failed(String? error) =>
        StatementState(items: state.items, loaded: state.loaded, error: error);
    final ApiResult<List<StatementItem>> result;
    try {
      result = await _repository.getMiniStatement();
    } catch (_) {
      // The repository contract is "never throws"; this keeps a broken one
      // from leaving loading stuck.
      if (!emit.isDone) emit(failed(''));
      return;
    }
    if (emit.isDone) return;
    switch (result) {
      case ApiSuccess(:final data):
        emit(StatementState(items: data, loaded: true));
      case ApiFailure(:final message, :final isHandledElsewhere):
        emit(
          failed(
            isHandledElsewhere ? null : (message.trim().isEmpty ? '' : message),
          ),
        );
    }
  }
}
