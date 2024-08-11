import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/app_enums.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// An Image Service class to:
/// * Generate Image in PNG file
/// * Capture Full Scroll View
/// * Save & Open Image
/// * Share Image
class ImageService {
  /// Generate image from captureFullScrollView.
  ///
  /// The GlobalKey **key** is the key for which widget will be captured.
  ///
  /// Save image or share depending on option.
  static Future<void> generateImage(
      {@required BuildContext context,
      @required GlobalKey key,
      @required String fileName,
      @required int option}) async {
    await captureFullScrollView(context: context, key: key, fileName: fileName)
        .then((String filePath) async {
      if (option == RECEIPT_DOWNLOAD_OPTION.DOWNLOAD.index) {
        await saveImage(filePath: filePath);
      } else if (option == RECEIPT_DOWNLOAD_OPTION.SHARE.index) {
        await shareImage(filePath: filePath);
      }
    });
  }

  /// Capture full scroll view.
  ///
  /// The GlobalKey **key** is the key for which widget will be captured.
  ///
  /// Make a PNG file & return the file path.
  static Future<String> captureFullScrollView({
    @required BuildContext context,
    @required GlobalKey key,
    @required String fileName,
    double pixelRatio = 3.0,
  }) async {
    RenderRepaintBoundary boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary;

    if (boundary != null) {
      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
      final ByteData byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData != null) {
        final Uint8List buffer = byteData.buffer.asUint8List();
        final String directory =
            (await getApplicationDocumentsDirectory()).path;
        final String filePath = '$directory/$fileName';
        final File file = File(filePath);

        await file.writeAsBytes(buffer);

        return file.path;
      }
    }

    showSnackBar(
        message: 'failed_to_capture_screenshot'.tr,
        type: SnackbarType.Failed.index);

    return "";
  }

  /// Save the image to gallery and open it.
  static Future<void> saveImage(
      {String filePath,
      String albumName = AppConstants.RECEIPT_IMAGE_ALBUM_NAME}) async {
    if (filePath.isNotEmpty) {
      await GallerySaver.saveImage(filePath, albumName: albumName)
          .then((value) {
        OpenFilex.open(filePath);
      }).catchError((onError) {
        showSnackBar(
            message: 'failed_to_save_screenshot'.tr,
            type: SnackbarType.Failed.index);
      });
    }
  }

  /// Share generated image.
  static Future<void> shareImage({String filePath}) async {
    if (filePath.isNotEmpty) {
      await Share.shareXFiles([XFile(filePath)]);
    }
  }
}
