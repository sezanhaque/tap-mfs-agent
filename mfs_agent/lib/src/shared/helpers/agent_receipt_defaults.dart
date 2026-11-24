import 'dart:io';

import 'package:agentapp/util/image_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:agentapp/receipt_kit/printer/printer.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual.dart';

/// Agent's side of `receipt_kit`, which never calls `.tr` itself: branding,
/// actions and every string, from Merchant's `app_receipt_defaults.dart` and
/// `app_printer_defaults.dart`.

/// Same values the old renderer used (`receipt_renderer.dart`).
ReceiptBrandingConfig agentReceiptBranding() => ReceiptBrandingConfig(
  title: 'money_receipt'.tr,
  footerText: ReceiptBrandingConfig.defaultFooterText,
  ussdCode: '*733#',
  tapLogo: const KitVisual.asset(path: ImageConstants.TAP_LOGO, size: 56),
  paidStamp: const KitVisual.asset(path: ImageConstants.PAID_LOGO, size: 56),
);

/// Save, Share and Print; Print only where the Android transport exists.
ResolvedReceiptActionsConfig agentReceiptActions() =>
    const ReceiptActionsConfig().resolved(
      defaultTargetPlatform,
      printSupported: Platform.isAndroid,
    );

ReceiptStrings agentReceiptStrings() => ReceiptStrings(
  close: 'close'.tr,
  save: 'save'.tr,
  share: 'share'.tr,
  print: 'print'.tr,
  savedToGallery: 'receipt_saved'.tr,
  saveFailed: 'receipt_save_failed'.tr,
  shareFailed: 'receipt_share_failed'.tr,
  permissionDenied: 'receipt_permission_denied'.tr,
  notEnoughStorage: 'not_enough_storage'.tr,
  openSettings: 'open_app_settings'.tr,
  genericError: 'something_went_wrong'.tr,
  retry: 'retry'.tr,
);

PrinterStrings agentPrinterStrings() => PrinterStrings(
  selectPrinter: 'select_printer'.tr,
  close: 'close'.tr,
  pairedDevices: 'paired_devices'.tr,
  availableDevices: 'available_devices'.tr,
  searching: 'printer_searching'.tr,
  refresh: 'refresh'.tr,
  noPrinterFound: 'printer_none_found'.tr,
  unknownDevice: 'unknown_device'.tr,
  pairingHint: 'printer_tap_to_print_hint'.tr,
  iosClassicHint: 'printer_ios_classic_hint'.tr,
  permissionDenied: 'printer_permission_denied'.tr,
  permissionPermanentlyDenied: 'printer_permission_permanently_denied'.tr,
  allowPermission: 'printer_allow_permission'.tr,
  openAppSettings: 'open_app_settings'.tr,
  bluetoothOff: 'printer_bluetooth_off'.tr,
  turnOnBluetooth: 'turn_on_bluetooth'.tr,
  locationOff: 'printer_location_off'.tr,
  unsupported: 'printer_unsupported'.tr,
  pairing: 'printer_pairing'.tr,
  rendering: 'printer_rendering'.tr,
  connecting: 'printer_connecting'.tr,
  sending: 'printer_sending'.tr,
  printingTo: (printer) => 'printer_printing_to'.trArgs([printer]),
  changePrinter: 'printer_change'.tr,
  done: 'printer_done'.tr,
  sent: 'printing_started'.tr,
  retry: 'retry'.tr,
  cancel: 'printer_cancel'.tr,
  testPrintHint: 'printer_test_print_hint'.tr,
  paperSize58: 'printer_paper_58'.tr,
  paperSize80: 'printer_paper_80'.tr,
  failureMessage: agentPrinterFailureMessage,
  testPage: agentPrintTestPageStrings(),
);

/// Message for a `PrinterFailure` code.
String agentPrinterFailureMessage(String code) => switch (code) {
  PrinterFailure.codePermissionDenied => 'printer_permission_denied'.tr,
  PrinterFailure.codePermissionPermanentlyDenied =>
    'printer_permission_permanently_denied'.tr,
  PrinterFailure.codeBluetoothOff => 'printer_bluetooth_off'.tr,
  PrinterFailure.codeLocationOff => 'printer_location_off'.tr,
  PrinterFailure.codeUnsupported => 'printer_unsupported'.tr,
  PrinterFailure.codeNotFound => 'printer_not_found'.tr,
  PrinterFailure.codePairFailed => 'printer_pairing_failed'.tr,
  PrinterFailure.codeConnectTimeout => 'printer_connect_timeout'.tr,
  PrinterFailure.codeConnectFailed ||
  PrinterFailure.codeNotConnected => 'printer_connect_failed'.tr,
  PrinterFailure.codeDisconnected => 'printer_disconnected'.tr,
  PrinterFailure.codeWriteFailed => 'printer_write_failed'.tr,
  PrinterFailure.codeBusy => 'printer_busy'.tr,
  PrinterFailure.codeCancelled => 'printer_cancelled'.tr,
  PrinterFailure.codeRenderFailed => 'printer_invalid_image'.tr,
  _ => 'something_went_wrong'.tr,
};

PrintTestPageStrings agentPrintTestPageStrings() => PrintTestPageStrings(
  title: 'printer_test_page_title'.tr,
  appLabel: 'printer_test_page_app'.tr,
  appName: 'printer_test_page_app_name'.tr,
  printerLabel: 'printer_test_page_printer'.tr,
  profileLabel: 'printer_test_page_profile'.tr,
  rulerHint: 'printer_test_page_ruler_hint'.tr,
  sampleEnglish: 'printer_test_page_sample_english'.tr,
  sampleBangla: 'printer_test_page_sample_bangla'.tr,
  tokenLabel: 'printer_test_page_token'.tr,
  end: 'printer_test_page_end'.tr,
);
