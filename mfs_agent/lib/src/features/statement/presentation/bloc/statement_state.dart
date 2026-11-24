import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:equatable/equatable.dart';

class StatementState extends Equatable {
  const StatementState({
    this.loading = false,
    this.items = const [],
    this.loaded = false,
    this.error,
  });

  final bool loading;

  /// Kept while a refresh runs or fails.
  final List<StatementItem> items;

  /// True once any fetch has succeeded, so an empty list can tell "no
  /// transactions" from "nothing fetched yet".
  final bool loaded;

  /// Cleared when a fetch starts, so a repeated failure is a new state. `''`
  /// means the UI shows its own generic text; `null` means no error to show
  /// (including a 406/409 that another flow already reports).
  final String? error;

  @override
  List<Object?> get props => [loading, items, loaded, error];
}
