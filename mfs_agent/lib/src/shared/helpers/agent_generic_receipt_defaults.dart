import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/receipt_kit/ui/kit_offscreen_capture.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual_view.dart';
import 'package:agentapp/src/shared/helpers/agent_receipt_defaults.dart';
import 'package:agentapp/src/shared/helpers/agent_receipt_ports.dart';

/// Agent's side of the generic receipt share, from Merchant's
/// `app_generic_receipt_defaults.dart`: the share bloc with the app's ports,
/// message and capture.
GenericReceiptShareBloc agentGenericReceiptShareBloc() =>
    GenericReceiptShareBloc(
      capture: agentCaptureGenericReceipt,
      ports: agentReceiptPorts(),
      failedMessage: () => 'receipt_share_failed'.tr,
    );

/// Draws [receipt] offscreen on the root overlay and returns its PNG; `null`
/// when there is no overlay. The Tap logo is warmed first, or the picture
/// has a hole where it goes; a slow or failed warm-up is not a failed share.
/// [overlay], [precache] and [capture] are replaced in tests.
Future<Uint8List?> agentCaptureGenericReceipt(
  GenericReceipt receipt, {
  OverlayState? overlay,
  Future<void> Function(KitVisual, {required BuildContext context}) precache =
      precacheKitVisual,
  Future<Uint8List?> Function(OverlayState, Widget, {required double width})
      capture =
      _capture,
}) async {
  overlay ??= Get.key.currentState?.overlay;
  if (overlay == null) return null;
  final tapLogo = agentReceiptBranding().tapLogo;
  try {
    await precache(
      tapLogo,
      context: overlay.context,
    ).timeout(ReceiptDialogConfig.defaultLogoTimeout);
  } on Object {
    // Capture without the logo rather than not at all.
  }
  if (!overlay.mounted) return null;
  return capture(
    overlay,
    GenericReceiptImage(receipt: receipt, tapLogo: tapLogo),
    width: GenericReceiptImage.width,
  );
}

Future<Uint8List?> _capture(
  OverlayState overlay,
  Widget picture, {
  required double width,
}) => captureOffscreenPng(overlay, picture, width: width);
