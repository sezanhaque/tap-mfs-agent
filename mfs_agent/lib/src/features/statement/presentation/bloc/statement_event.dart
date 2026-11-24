import 'package:equatable/equatable.dart';

sealed class StatementEvent extends Equatable {
  const StatementEvent();

  @override
  List<Object?> get props => const [];
}

/// First load, retry and refresh. Dropped while a load runs (`droppable()`).
final class StatementRequested extends StatementEvent {
  const StatementRequested();
}
