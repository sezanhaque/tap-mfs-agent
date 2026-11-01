import 'print_job.dart';
import 'print_job_bloc.dart';
import 'print_job_event.dart';
import 'print_job_state.dart';

/// Owns the one [PrintJobBloc] for the app. Registered in GetIt as a
/// singleton (§6.3): the dialog that started a job may close while bytes
/// are still going out, and the connection must still be released.
class PrintJobService {
  PrintJobService(this.bloc);

  final PrintJobBloc bloc;

  bool get isBusy => bloc.state is! PrintIdle;

  /// Starts [job]; a job already running wins (`droppable()`).
  void start(PrintJob job) => bloc.add(PrintRequested(job));

  /// The sheet closed: stop discovery, cancel a write, disconnect.
  void cancel() => bloc.add(const PrintCancelled());
}
