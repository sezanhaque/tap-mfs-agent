import 'package:agentapp/src/shared/helpers/agent_printer_prefs.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_device.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AgentPrinterPrefs prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = AgentPrinterPrefs(await SharedPreferences.getInstance());
  });

  test('nothing remembered at first', () {
    expect(prefs.lastDevice, isNull);
    expect(prefs.profileIdFor('x'), isNull);
  });

  test('remembers the last device with name and bonded state', () async {
    await prefs.rememberDevice(
      const PrinterDevice(id: 'AA:BB', name: 'MP58', bonded: true, rssi: -50),
    );
    expect(
      prefs.lastDevice,
      const PrinterDevice(id: 'AA:BB', name: 'MP58', bonded: true),
    );

    await prefs.rememberDevice(const PrinterDevice(id: 'CC:DD'));
    expect(prefs.lastDevice, const PrinterDevice(id: 'CC:DD'));

    await prefs.forgetDevice();
    expect(prefs.lastDevice, isNull);
  });

  test('profile is kept per device', () async {
    await prefs.setProfileId('AA:BB', 'mm80');
    expect(prefs.profileIdFor('AA:BB'), 'mm80');
    expect(prefs.profileIdFor('CC:DD'), isNull);
  });

  test('uses Merchant\'s keys', () async {
    await prefs.rememberDevice(
      const PrinterDevice(id: 'AA:BB', name: 'MP58', bonded: true),
    );
    await prefs.setProfileId('AA:BB', 'mm80');
    final raw = await SharedPreferences.getInstance();
    expect(raw.getString('APP_PRINTER_LAST_DEVICE_ID'), 'AA:BB');
    expect(raw.getString('APP_PRINTER_LAST_DEVICE_NAME'), 'MP58');
    expect(raw.getBool('APP_PRINTER_LAST_DEVICE_BONDED'), isTrue);
    expect(raw.getString('APP_PRINTER_PROFILE_AA:BB'), 'mm80');
  });

  group('S6 migration from printer_mac_address', () {
    test(
      'old MAC becomes the last device, bonded, no name; old key removed',
      () async {
        SharedPreferences.setMockInitialValues({
          'printer_mac_address': '11:22:33:44:55:66',
        });
        final raw = await SharedPreferences.getInstance();
        final migrated = AgentPrinterPrefs(raw);
        expect(
          migrated.lastDevice,
          const PrinterDevice(id: '11:22:33:44:55:66', bonded: true),
        );
        expect(raw.containsKey('printer_mac_address'), isFalse);
        expect(raw.containsKey('APP_PRINTER_LAST_DEVICE_NAME'), isFalse);
      },
    );

    test('an existing last device wins; old key removed', () async {
      SharedPreferences.setMockInitialValues({
        'printer_mac_address': '11:22:33:44:55:66',
        'APP_PRINTER_LAST_DEVICE_ID': 'AA:BB',
        'APP_PRINTER_LAST_DEVICE_NAME': 'MP58',
        'APP_PRINTER_LAST_DEVICE_BONDED': false,
      });
      final raw = await SharedPreferences.getInstance();
      final migrated = AgentPrinterPrefs(raw);
      expect(
        migrated.lastDevice,
        const PrinterDevice(id: 'AA:BB', name: 'MP58'),
      );
      expect(raw.containsKey('printer_mac_address'), isFalse);
    });

    test('an empty old MAC migrates nothing', () async {
      SharedPreferences.setMockInitialValues({'printer_mac_address': ''});
      final raw = await SharedPreferences.getInstance();
      expect(AgentPrinterPrefs(raw).lastDevice, isNull);
      expect(raw.containsKey('APP_PRINTER_LAST_DEVICE_ID'), isFalse);
    });

    test('the migration is persisted', () async {
      SharedPreferences.setMockInitialValues({
        'printer_mac_address': '11:22:33:44:55:66',
      });
      AgentPrinterPrefs(await SharedPreferences.getInstance());
      await pumpEventQueue();
      final reloaded = await SharedPreferences.getInstance();
      await reloaded.reload();
      expect(
        reloaded.getString('APP_PRINTER_LAST_DEVICE_ID'),
        '11:22:33:44:55:66',
      );
      expect(reloaded.getBool('APP_PRINTER_LAST_DEVICE_BONDED'), isTrue);
      expect(reloaded.containsKey('printer_mac_address'), isFalse);
    });
  });
}
