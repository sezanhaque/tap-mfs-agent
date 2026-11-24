import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `lib/receipt_kit` is a package-to-be: it must not reach into the app, use
/// GetX, or look up translations. Strings arrive already translated.
void main() {
  test('lib/receipt_kit stays free of app, GetX and translation lookups', () {
    final root = Directory('lib/receipt_kit');
    final rootUri = root.absolute.uri.toString();
    final files = root
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();

    // A moved or mistyped root must not pass vacuously.
    expect(files.length, greaterThan(40), reason: 'scanned too few files');

    final directive = RegExp(
      r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''',
    );
    final translation = RegExp(r'\.(?:tr|trArgs|trParams)\b');
    final violations = <String>[];

    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        // shortcut: a `//` inside a string literal also truncates the line;
        // upgrade to a real tokenizer if that ever hides a lookup.
        final code = lines[i].replaceFirst(RegExp(r'//.*$'), '');
        final where = '${file.path}:${i + 1}';

        final uri = directive.firstMatch(code)?.group(1);
        if (uri != null) {
          if (uri.startsWith('package:agentapp') ||
              uri.startsWith('package:get/')) {
            violations.add('$where forbidden import "$uri"');
          } else if (!uri.contains(':') &&
              !file.absolute.uri.resolve(uri).toString().startsWith(rootUri)) {
            violations.add('$where import escapes lib/receipt_kit "$uri"');
          }
        }
        if (translation.hasMatch(code)) {
          violations.add('$where translation lookup: ${lines[i].trim()}');
        }
      }
    }

    expect(violations, isEmpty, reason: '\n${violations.join('\n')}');
  });
}
