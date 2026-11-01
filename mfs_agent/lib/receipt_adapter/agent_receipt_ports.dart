import 'dart:async';
import 'dart:io';

import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

import '../receipt_kit/receipt/receipt.dart';

/// Cache folder that holds only the latest saved receipt: the previous one
/// is already in the gallery, so nothing piles up (Merchant's rule).
const String agentReceiptExportsFolder = 'image_exports';

/// Gallery, share sheet, snack bar, app settings and haptic for the receipt
/// dialog. The parameters exist for tests; the defaults are the plugins.
ReceiptPorts agentReceiptPorts({
  Future<Directory> Function() tempDir = getTemporaryDirectory,
  Future<bool> Function() hasAccess = Gal.hasAccess,
  Future<bool> Function() requestAccess = Gal.requestAccess,
  Future<void> Function(String path, {String? album}) putImage = Gal.putImage,
  Future<void> Function(String path) openImage = _openImage,
  Future<ShareResult> Function(ShareParams params)? share,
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
      return switch (error.type) {
        GalExceptionType.accessDenied => ReceiptExportOutcome.permissionDenied,
        GalExceptionType.notEnoughSpace =>
          ReceiptExportOutcome.notEnoughStorage,
        _ => ReceiptExportOutcome.failed,
      };
    } catch (_) {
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
          return ReceiptExportOutcome.success;
        } catch (_) {
          return ReceiptExportOutcome.failed;
        }
      },
  showMessage: agentShowReceiptMessage,
  openSettings: () async {
    await openAppSettings();
  },
  haptic: HapticFeedback.lightImpact,
);

/// Agent's snack bar has no action button, so [actionLabel] / [onAction]
/// (Merchant's "Open Settings" on a refused photo permission) are dropped.
void agentShowReceiptMessage(
  String message, {
  required ReceiptMessageKind kind,
  String? actionLabel,
  void Function()? onAction,
}) => showSnackBar(
  message: message,
  type: switch (kind) {
    ReceiptMessageKind.success => SnackbarType.Success.index,
    ReceiptMessageKind.failure => SnackbarType.Failed.index,
    ReceiptMessageKind.warning => SnackbarType.Warning.index,
  },
);

Future<void> _openImage(String path) => OpenFilex.open(path, type: 'image/png');
