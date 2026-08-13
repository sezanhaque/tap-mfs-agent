import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/services/receipt_renderer.dart';
import 'package:agentapp/services/thermal_printer_service.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:get/get.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Drives printer selection and printing for the receipt screens.
///
/// The picker opens on every print, so the last printer used is remembered only
/// to highlight it in the list, never to print to it implicitly.
class PrinterController extends GetxController {
  final SharedPreferences sharedPreferences;

  PrinterController({required this.sharedPreferences});

  // Get the instance of the controller from anywhere in the app.
  static PrinterController get instance => Get.find();

  /// SharedPreferences key for the last printer used.
  static const String _macKey = 'printer_mac_address';

  /// Paired devices shown in the picker, probable printers first.
  final RxList<BluetoothInfo> devices = <BluetoothInfo>[].obs;

  /// True while the paired list is being read.
  final RxBool isLoadingDevices = false.obs;

  /// True from the moment printing starts until the socket is closed.
  final RxBool isPrinting = false.obs;

  /// Whether the Bluetooth radio was on the last time it was checked.
  final RxBool isBluetoothOn = false.obs;

  /// True when a Bluetooth permission was denied with "Don't ask again", so the
  /// picker can send the agent to App Info — the only place that state can be
  /// undone.
  final RxBool permissionBlocked = false.obs;

  /// MAC address of the printer used last, empty until one has been picked.
  ///
  /// Only drives the highlight in the picker — printing always uses the device
  /// the agent just selected, never this.
  final RxString savedMac = ''.obs;

  @override
  void onInit() {
    super.onInit();
    savedMac.value = sharedPreferences.getString(_macKey) ?? '';
  }

  /// Refresh the adapter state and the paired device list.
  Future<void> loadDevices() async {
    isLoadingDevices.value = true;

    try {
      final PrinterFailure? failure =
          await ThermalPrinterService.ensurePermission();
      permissionBlocked.value =
          failure == PrinterFailure.permissionPermanentlyDenied;

      if (failure != null) {
        _showFailure(failure);
        devices.clear();
        return;
      }

      isBluetoothOn.value = await ThermalPrinterService.isBluetoothOn;
      if (!isBluetoothOn.value) {
        devices.clear();
        return;
      }

      devices.value = await ThermalPrinterService.likelyPrinters();
    } finally {
      isLoadingDevices.value = false;
    }
  }

  /// Switch the Bluetooth radio on and repopulate the picker.
  ///
  /// The system dialog keeps the agent inside the sheet, so the list can simply
  /// reload once it is answered. When the dialog cannot be raised (or is
  /// declined) this falls back to the Bluetooth settings screen; [loadDevices]
  /// runs either way, which also covers the agent returning from Settings with
  /// the radio switched on.
  Future<void> enableBluetooth() async {
    final bool enabled = await ThermalPrinterService.requestEnableBluetooth();
    if (!enabled) await ThermalPrinterService.openBluetoothSettings();

    await loadDevices();
  }

  /// Record [device] as the most recently used printer, so the picker can
  /// highlight it next time.
  Future<void> selectPrinter(BluetoothInfo device) async {
    savedMac.value = device.macAdress;

    await sharedPreferences.setString(_macKey, device.macAdress);
  }

  /// Print [data] on the printer at [macAddress].
  ///
  /// The address is passed in rather than read from [savedMac] so a receipt can
  /// only ever go to the printer the agent just picked.
  Future<bool> printReceipt(
    ReceiptData data, {
    required String macAddress,
    PaperSize paperSize = ThermalPrinterService.defaultPaperSize,
  }) async {
    isPrinting.value = true;

    try {
      final PrinterResult result = await ThermalPrinterService.printReceipt(
        macAddress: macAddress,
        data: data,
        paperSize: paperSize,
      );

      if (result.ok) {
        showSnackBar(
          message: 'printing_started'.tr,
          type: SnackbarType.Success.index,
        );
      } else {
        _showFailure(result.failure!);
      }

      return result.ok;
    } finally {
      isPrinting.value = false;
    }
  }

  /// Print the capability self-test page on the printer at [macAddress].
  ///
  /// Diagnostic reached by long-pressing a device in the picker: prints
  /// numbered blocks that reveal which ESC/POS commands the firmware supports.
  Future<void> printSelfTest(String macAddress) async {
    if (isPrinting.value) return;
    isPrinting.value = true;

    try {
      final PrinterResult result = await ThermalPrinterService.printSelfTest(
        macAddress: macAddress,
      );

      if (result.ok) {
        showSnackBar(
          message: 'printing_started'.tr,
          type: SnackbarType.Success.index,
        );
      } else {
        _showFailure(result.failure!);
      }
    } finally {
      isPrinting.value = false;
    }
  }

  /// Map a [PrinterFailure] onto a message the agent can act on.
  void _showFailure(PrinterFailure failure) {
    final String message = switch (failure) {
      PrinterFailure.permissionDenied => 'printer_permission_denied'.tr,
      PrinterFailure.permissionPermanentlyDenied =>
        'printer_permission_permanently_denied'.tr,
      PrinterFailure.bluetoothOff => 'printer_bluetooth_off'.tr,
      PrinterFailure.connectFailed => 'printer_connect_failed'.tr,
      PrinterFailure.writeFailed => 'printer_write_failed'.tr,
    };

    showSnackBar(message: message, type: SnackbarType.Failed.index);
  }
}
