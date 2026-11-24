import 'package:agentapp/src/shared/helpers/agent_kit_logger.dart';
import 'package:agentapp/receipt_kit/core/kit_logger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('forwards warning and error, with and without error objects', () {
    final KitLogger logger = AgentKitLogger();
    expect(() => logger.warning('connect slow'), returnsNormally);
    expect(
      () => logger.warning('connect slow', StateError('x'), StackTrace.current),
      returnsNormally,
    );
    expect(() => logger.error('render failed'), returnsNormally);
    expect(
      () => logger.error('render failed', StateError('x'), StackTrace.current),
      returnsNormally,
    );
  });
}
