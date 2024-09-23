import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/app_enums.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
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
  /// Use "RepaintBoundary" as the parent for the widget you want to capture.
  /// Use GlobalKey key property for RepaintBoundary key parameter.
  ///
  /// Save image or share depending on option.
  static Future<void> generateImage(
      {required BuildContext context,
      required GlobalKey key,
      required String fileName,
      required int option}) async {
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
    required BuildContext context,
    required GlobalKey key,
    required String fileName,
    double pixelRatio = 3.0,
  }) async {
    RenderRepaintBoundary boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary;

    final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);

    if (byteData != null) {
      File file = await createImageFile(
          fileName: fileName, imageBytes: byteData.buffer.asUint8List());

      return file.path;
    }
  
    showSnackBar(
        message: 'failed_to_capture_image'.tr, type: SnackbarType.Failed.index);

    return "";
  }

  /// Capture Widget using Screenshot Package and then generate an image from that widget.
  ///
  /// It will generate image without rendering the widget.
  static Future<void> generateImageFromWidget({
    required BuildContext context,
    required Widget widget,
    required String fileName,
    required int option,
    required ScrollController scrollController,
    double pixelRatio = 6,
    double targetWidth = 400,
  }) async {
    ScreenshotController screenshotController = ScreenshotController();

    // Ensure the scrollable widget is laid out before calculating dimensions
    await Future.delayed(Duration(milliseconds: 100));

    // Calculate the total height of the scrollable content
    double totalHeight = scrollController.position.maxScrollExtent +
        scrollController.position.viewportDimension;

    // Capture the widget offscreen
    final Uint8List? imageBytes = await screenshotController.captureFromWidget(
      widget,
      context: context,
      pixelRatio: pixelRatio,
      targetSize: Size(targetWidth, totalHeight),
    );

    // if image capture successfully
    if (imageBytes != null) {
      // create file
      final File? file =
          await createImageFile(fileName: fileName, imageBytes: imageBytes);

      // if file created successfully
      if (file != null) {
        // save image or share image depending on option
        if (option == RECEIPT_DOWNLOAD_OPTION.DOWNLOAD.index) {
          await saveImage(filePath: file.path);
          // await saveImage(fileName: fileName, imageBytes: imageBytes);
        } else if (option == RECEIPT_DOWNLOAD_OPTION.SHARE.index) {
          await shareImage(filePath: file.path);
        }
      } else {
        showSnackBar(
            message: 'failed_to_create_file'.tr,
            type: SnackbarType.Failed.index);
      }
    } else {
      showSnackBar(
          message: 'failed_to_capture_image'.tr,
          type: SnackbarType.Failed.index);
    }
  }

  /// Create a file as per fileName and image.
  static Future<File> createImageFile(
      {required String fileName, required Uint8List imageBytes}) async {
    final String directory = (await getApplicationDocumentsDirectory()).path;
    final String filePath = '$directory/$fileName';
    final File file = File(filePath);

    await file.writeAsBytes(imageBytes);

    return file;
  }

  /// Save the image to gallery and open it.
  static Future<void> saveImage(
      {required String filePath,
      String albumName = AppConstants.RECEIPT_IMAGE_ALBUM_NAME}) async {
    if (!filePath.isNullOrEmpty()) {
      await GallerySaver.saveImage(filePath, albumName: albumName)
          .then((value) {
        OpenFilex.open(filePath);
      }).catchError((onError) {
        showSnackBar(
            message: 'failed_to_save_image'.tr,
            type: SnackbarType.Failed.index);
      });
    }
  }

  /// Save the image to gallery using ImageGallerySaver and open it.
  // static Future<void> saveImage({
  //   required String fileName,
  //   required Uint8List imageBytes
  // }) async {
  //   final result = await ImageGallerySaver.saveImage(
  //     imageBytes,
  //     name: fileName,
  //     quality: 100
  //   );

  //   // Check if the image was saved successfully
  //   if (result['isSuccess'] == true && result['filePath'] != null) {
  //     final filePath = result['filePath'];
  //     print('Image saved successfully at: $filePath');

  //     // Open the saved image using OpenFilex
  //     await OpenFilex.open(filePath);
  //   } else {
  //     showSnackBar(
  //       message: 'failed_to_save_image'.tr,
  //       type: SnackbarType.Failed.index,
  //     );
  //   }
  // }

  /// Share generated image.
  static Future<void> shareImage({required String filePath}) async {
    if (!filePath.isNullOrEmpty()) {
      await Share.shareXFiles([XFile(filePath)]);
    }
  }
}
