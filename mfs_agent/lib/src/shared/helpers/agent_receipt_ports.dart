import 'package:agentapp/services/telemetry.dart';
import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

import 'package:agentapp/receipt_kit/receipt/receipt.dart';

/// Cache folder that holds only the latest saved receipt: the previous one
/// is already in the gallery, so nothing piles up (Merchant's rule).
const String agentReceiptExportsFolder = 'image_exports';

/// Gallery, share sheet, message bar, app settings and haptic for the
/// receipt dialog. The parameters exist for tests; the defaults are the
/// plugins.
ReceiptPorts agentReceiptPorts({
  Future<Directory> Function() tempDir = getTemporaryDirectory,
  Future<bool> Function() hasAccess = Gal.hasPermission,
  Future<bool> Function() requestAccess = Gal.requestPermission,
  Future<void> Function(String path, {String? album}) putImage = Gal.putImage,
  Future<void> Function(String path) openImage = _openImage,
  Future<ShareResult> Function(ShareParams params)? share,
  Future<void> Function() openSettings = _openAppSettings,
}) => ReceiptPorts(
  saveImage: (Uint8List png, {required String fileName}) async {
    try {
      if (!await hasAccess() && !await requestAccess()) {
        return ReceiptExportOutcome.permissionDenied;
      }
      final folder = Directory(
        '${(await tempDir()).path}/$agentReceiptExportsFolder',
      );
      if (await folder.exists()) await folder.delete(recursive: true);
      await folder.create(recursive: true);
      final file = File('${folder.path}/$fileName.png');
      await file.writeAsBytes(png, flush: true);
      await putImage(file.path, album: AppConstants.RECEIPT_IMAGE_ALBUM_NAME);
      // The save already succeeded; a viewer that will not open is ignored.
      unawaited(openImage(file.path).catchError((Object _) {}));
      return ReceiptExportOutcome.success;
    } on GalException catch (error) {
      log('Receipt save failed: ${error.type}', name: _tag);
      return switch (error.type) {
        GalExceptionType.permissionDenied => ReceiptExportOutcome.permissionDenied,
        GalExceptionType.notEnoughSpace =>
          ReceiptExportOutcome.notEnoughStorage,
        _ => ReceiptExportOutcome.failed,
      };
    } catch (error) {
      log('Receipt save failed: ${error.runtimeType}', name: _tag);
      return ReceiptExportOutcome.failed;
    }
  },
  shareImage:
      (
        Uint8List png, {
        required String fileName,
        String? text,
        Rect? origin,
      }) async {
        try {
          await (share ?? SharePlus.instance.share)(
            ShareParams(
              files: [
                XFile.fromData(
                  png,
                  mimeType: 'image/png',
                  name: '$fileName.png',
                ),
              ],
              // `XFile.fromData` drops the name on every platform but the web.
              fileNameOverrides: ['$fileName.png'],
              text: text,
              sharePositionOrigin: origin,
            ),
          );
          Telemetry.receipt('share');
          return ReceiptExportOutcome.success;
        } catch (error) {
          log('Receipt share failed: ${error.runtimeType}', name: _tag);
          return ReceiptExportOutcome.failed;
        }
      },
  showMessage: agentShowReceiptMessage,
  openSettings: openSettings,
  haptic: HapticFeedback.lightImpact,
);

const String _tag = 'AgentReceiptPorts';

Future<void> _openAppSettings() async {
  await openAppSettings();
}

Future<void> _openImage(String path) => OpenFilex.open(path, type: 'image/png');

OverlayEntry? _message;
OverlayState? _messageOverlay;
Timer? _messageTimer;

/// Shows [message] at the top of the screen on the root navigator's overlay,
/// above every route: the receipt dialog and the printer sheet have no
/// Scaffold, and Agent's `showSnackBar` would draw in the page behind them
/// (Merchant's `showWithKey`). Colours follow `showSnackBar`; [actionLabel]
/// with [onAction] adds a button that closes the bar and runs [onAction]. A
/// new message replaces the one showing.
void agentShowReceiptMessage(
  String message, {
  required ReceiptMessageKind kind,
  String? actionLabel,
  void Function()? onAction,
}) {
  final overlay = Get.key.currentState?.overlay;
  if (overlay == null) return;
  _hideMessage();
  final hasAction = actionLabel != null && onAction != null;
  // White on every kind, matching Agent's `showSnackBar` (product decision);
  // on PrimaryColor and Yellow400 it is below WCAG AA (~2.8:1 / ~2:1).
  final foreground = Colors.white;
  final entry = OverlayEntry(
    builder: (context) => Positioned(
      left: Dimensions.PADDING_SIZE_SMALL,
      right: Dimensions.PADDING_SIZE_SMALL,
      top:
          MediaQuery.paddingOf(context).top +
          Dimensions.PADDING_SIZE_EXTRA_LARGE,
      child: Semantics(
        liveRegion: true,
        child: Material(
          color: switch (kind) {
            ReceiptMessageKind.success => PrimaryColor.withValues(alpha: 0.9),
            ReceiptMessageKind.failure => ErrorColor.withValues(alpha: 0.9),
            ReceiptMessageKind.warning => Yellow400.withValues(alpha: 0.9),
          },
          elevation: 6,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(message, style: TextStyle(color: foreground)),
                  ),
                ),
                if (hasAction)
                  TextButton(
                    onPressed: () {
                      _hideMessage();
                      onAction();
                    },
                    child: Text(
                      actionLabel,
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  _message = entry;
  _messageOverlay = overlay;
  // Longer with an action, so there is time to reach it.
  _messageTimer = Timer(Duration(seconds: hasAction ? 6 : 3), _hideMessage);
}

void _hideMessage() {
  _messageTimer?.cancel();
  _messageTimer = null;
  final entry = _message;
  _message = null;
  // The overlay is gone when the app was torn down (tests).
  if (entry != null && (_messageOverlay?.mounted ?? false)) entry.remove();
  _messageOverlay = null;
}
