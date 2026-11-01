import 'package:flutter_test/flutter_test.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_device.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_failure.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_profile.dart';

void main() {
  group('PrinterProfile', () {
    test('presets', () {
      expect(PrinterProfile.mm58.dotsPerLine, 384);
      expect(PrinterProfile.mm58.bytesPerLine, 48);
      expect(PrinterProfile.mm80.dotsPerLine, 576);
      expect(PrinterProfile.byId('mm80'), PrinterProfile.mm80);
      expect(PrinterProfile.byId('nope'), PrinterProfile.mm58);
      expect(PrinterProfile.byId(null), PrinterProfile.mm58);
    });
  });

  group('PrinterFailure', () {
    test('decodes known codes and keeps unknown messages', () {
      expect(
        PrinterFailure.fromCode('connect-timeout'),
        const PrinterFailure.connectTimeout(),
      );
      final unknown = PrinterFailure.fromCode('weird', 'boom');
      expect(unknown.code, PrinterFailure.codeUnknown);
      expect(unknown.message, 'boom');
      expect(PrinterFailure.fromCode(null).code, PrinterFailure.codeUnknown);
    });

    test('retriable only for transport problems', () {
      expect(const PrinterFailure.connectFailed().isRetriable, isTrue);
      expect(const PrinterFailure.writeFailed().isRetriable, isTrue);
      expect(const PrinterFailure.permissionDenied().isRetriable, isFalse);
      expect(const PrinterFailure.bluetoothOff().isRetriable, isFalse);
    });
  });

  group('PrinterDevice', () {
    test('sorts probable printers first, hides nothing', () {
      const headset = PrinterDevice(id: '1', name: 'JBL Flip');
      const printer = PrinterDevice(id: '2', name: 'MP58C7');
      const unnamed = PrinterDevice(id: '3');
      expect(sortPrintersFirst([headset, unnamed, printer]), [
        printer,
        headset,
        unnamed,
      ]);
      expect(unnamed.hasName, isFalse);
    });
  });
}
