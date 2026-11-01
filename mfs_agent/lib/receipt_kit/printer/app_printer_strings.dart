import 'print_job.dart';

/// Every string the printer sheet shows, already translated. Built in the
/// app layer (the Agent adapter, with GetX `.tr`).
final class PrinterStrings {
  const PrinterStrings({
    required this.selectPrinter,
    required this.close,
    required this.pairedDevices,
    required this.availableDevices,
    required this.searching,
    required this.refresh,
    required this.noPrinterFound,
    required this.unknownDevice,
    required this.pairingHint,
    required this.iosClassicHint,
    required this.permissionDenied,
    required this.permissionPermanentlyDenied,
    required this.allowPermission,
    required this.openAppSettings,
    required this.bluetoothOff,
    required this.turnOnBluetooth,
    required this.locationOff,
    required this.unsupported,
    required this.pairing,
    required this.rendering,
    required this.connecting,
    required this.sending,
    required this.printingTo,
    required this.changePrinter,
    required this.done,
    required this.sent,
    required this.retry,
    required this.cancel,
    required this.testPrintHint,
    required this.paperSize58,
    required this.paperSize80,
    required this.failureMessage,
    required this.testPage,
  });

  final String selectPrinter;
  final String close;
  final String pairedDevices;
  final String availableDevices;
  final String searching;
  final String refresh;
  final String noPrinterFound;
  final String unknownDevice;
  final String pairingHint;

  /// iOS only: Bluetooth Classic printers cannot be reached (C5).
  final String iosClassicHint;
  final String permissionDenied;
  final String permissionPermanentlyDenied;
  final String allowPermission;
  final String openAppSettings;
  final String bluetoothOff;
  final String turnOnBluetooth;
  final String locationOff;
  final String unsupported;
  final String pairing;
  final String rendering;
  final String connecting;
  final String sending;

  /// `Printing to {printer}`.
  final String Function(String printer) printingTo;
  final String changePrinter;
  final String done;
  final String sent;
  final String retry;
  final String cancel;
  final String testPrintHint;
  final String paperSize58;
  final String paperSize80;

  /// Message for a failure code.
  final String Function(String code) failureMessage;
  final PrintTestPageStrings testPage;
}
