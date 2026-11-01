/// The logging surface the print module is allowed to see: only what
/// `PrintJobBloc` calls (Merchant's `SharedLogger`, minus `debug`). The app
/// passes an adapter over its own logger.
abstract interface class KitLogger {
  void warning(String message, [Object? error, StackTrace? stackTrace]);

  void error(String message, [Object? error, StackTrace? stackTrace]);
}
