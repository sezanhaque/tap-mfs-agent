import 'package:agentapp/controller/splash_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isVersionLower', () {
    test('compares parts numerically, not as strings', () {
      expect(isVersionLower('2.0.17', '2.1.0'), isTrue);
      expect(isVersionLower('2.0.9', '2.0.17'), isTrue);
      expect(isVersionLower('2.0.17', '2.0.9'), isFalse);
      expect(isVersionLower('1.10.0', '1.9.0'), isFalse);
    });

    test('equal versions are not lower', () {
      expect(isVersionLower('2.0.17', '2.0.17'), isFalse);
      expect(isVersionLower('2.1', '2.1.0'), isFalse);
      expect(isVersionLower('2.1.0', '2.1'), isFalse);
    });

    test('shorter version pads with zeros', () {
      expect(isVersionLower('2.1', '2.1.1'), isTrue);
    });

    test('null or empty required version never forces update', () {
      expect(isVersionLower('2.0.17', null), isFalse);
      expect(isVersionLower('2.0.17', ''), isFalse);
      expect(isVersionLower('2.0.17', '  '), isFalse);
    });
  });

  group('isVersionBlacklisted', () {
    test('matches an entry in a comma-separated list', () {
      expect(isVersionBlacklisted('2.0.17', '2.0.15, 2.0.17'), isTrue);
      expect(isVersionBlacklisted('2.0.17', '2.0.17'), isTrue);
    });

    test('does not match partial versions', () {
      expect(isVersionBlacklisted('2.0.1', '2.0.15, 2.0.17'), isFalse);
    });

    test('null or empty blacklist matches nothing', () {
      expect(isVersionBlacklisted('2.0.17', null), isFalse);
      expect(isVersionBlacklisted('2.0.17', ''), isFalse);
    });
  });
}
