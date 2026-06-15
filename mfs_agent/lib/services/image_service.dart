import 'dart:io';
import 'dart:ui' as ui;

import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

// import 'package:gallery_saver/gallery_saver.dart';
// import 'package:image_gallery_saver/image_gallery_saver.dart';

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
  static Future<void> generateImage({
    required BuildContext context,
    required GlobalKey key,
    required String fileName,
    required int option,
  }) async {
    await captureFullScrollView(
      context: context,
      key: key,
      fileName: fileName,
    ).then((String filePath) async {
      if (option == RECEIPT_DOWNLOAD_OPTION.DOWNLOAD.index) {
        // await saveImage(filePath: filePath);
      } else if (option == RECEIPT_DOWNLOAD_OPTION.SHARE.index) {
        // await shareImage(filePath: filePath);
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
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );

    if (byteData != null) {
      File file = await createFile(
        fileName: fileName,
        imageBytes: byteData.buffer.asUint8List(),
      );

      return file.path;
    }

    showSnackBar(
      message: 'failed_to_capture_image'.tr,
      type: SnackbarType.Failed.index,
    );

    return "";
  }

  /// Capture Widget using Screenshot Package and then generate an image from that widget.
  ///
  /// It will generate image without rendering the widget.
  ///
  /// This function calls saveImage function to save and open image
  /// which uses Gallery_Saver & OpenFilex to save and open image.
  ///
  /// We are trying not to use Gallery_Saver as it is not maintained.
  ///
  /// it has a dependency on http 0.13 package for which we cannot update
  /// the http package to latest version.
  ///
  /// So whenever we need to update http package then we need to
  /// switch this function with the other implementation.
  // static Future<void> generateImageFromWidget({
  //   required BuildContext context,
  //   required Widget widget,
  //   required String fileName,
  //   required int option,
  //   required ScrollController scrollController,
  //   double pixelRatio = 6,
  //   double targetWidth = 400,
  // }) async {
  //   ScreenshotController screenshotController = ScreenshotController();

  //   // Ensure the scrollable widget is laid out before calculating dimensions
  //   // await Future.delayed(Duration(milliseconds: 100));

  //   // Calculate the total height of the scrollable content
  //   double totalHeight = scrollController.position.maxScrollExtent +
  //       scrollController.position.viewportDimension;

  //   // Capture the widget offscreen
  //   final Uint8List? imageBytes = await screenshotController.captureFromWidget(
  //     widget,
  //     context: context,
  //     pixelRatio: pixelRatio,
  //     targetSize: Size(targetWidth, totalHeight),
  //   );

  //   // if image capture successfully
  //   if (imageBytes != null) {
  //     // create file
  //     final File? file =
  //         await createImageFile(fileName: fileName, imageBytes: imageBytes);

  //     // if file created successfully
  //     if (file != null) {
  //       // save image or share image depending on option
  //       if (option == RECEIPT_DOWNLOAD_OPTION.DOWNLOAD.index) {
  //         await saveImage(filePath: file.path);
  //       } else if (option == RECEIPT_DOWNLOAD_OPTION.SHARE.index) {
  //         await shareImage(file: file);
  //       }
  //     } else {
  //       showSnackBar(
  //           message: 'failed_to_create_file'.tr,
  //           type: SnackbarType.Failed.index);
  //     }
  //   } else {
  //     showSnackBar(
  //         message: 'failed_to_capture_image'.tr,
  //         type: SnackbarType.Failed.index);
  //   }
  // }

  /// Capture Widget using Screenshot Package and then generate an image from that widget.
  ///
  /// It will generate image without rendering the widget.
  ///
  /// This function uses GAL plugin to save image.
  /// OpenFilex to open image.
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
    // await Future.delayed(Duration(milliseconds: 100));

    // Calculate the total height of the scrollable content
    double totalHeight =
        scrollController.position.maxScrollExtent +
        scrollController.position.viewportDimension;

    // Capture the widget offscreen
    final Uint8List imageBytes = await screenshotController.captureFromWidget(
      widget,
      context: context,
      pixelRatio: pixelRatio,
      targetSize: Size(targetWidth, totalHeight),
    );

    // if image capture successfully
    final File file = await createFile(
      fileName: fileName,
      imageBytes: imageBytes,
    );

    // If file created successfully
    if (await file.exists()) {
      if (option == RECEIPT_DOWNLOAD_OPTION.DOWNLOAD.index) {
        try {
          // Save Image
          await Gal.putImage(
            file.path,
            album: AppConstants.RECEIPT_IMAGE_ALBUM_NAME,
          );

          // Open Image
          await openFile(file: file);

          // Force media scan to show the image in the gallery
          await scanFile(file.uri.toString());
        } on GalException catch (e) {
          showSnackBar(
            message: e.type.message,
            type: SnackbarType.Failed.index,
          );
        }
      } else if (option == RECEIPT_DOWNLOAD_OPTION.SHARE.index) {
        await shareFile(file: file, text: fileName, title: 'share_text'.tr);
      }
    } else {
      showSnackBar(
        message: 'failed_to_create_file'.tr,
        type: SnackbarType.Failed.index,
      );
    }
  }

  /// Capture Widget using Screenshot Package and then generate an image from that widget.
  ///
  /// It will generate image without rendering the widget.
  ///
  /// This function uses Method Channel to to save & open image.
  // static Future<void> generateImageFromWidget({
  //   required BuildContext context,
  //   required Widget widget,
  //   required String fileName,
  //   required int option,
  //   required ScrollController scrollController,
  //   double pixelRatio = 6,
  //   double targetWidth = 400,
  // }) async {
  //   ScreenshotController screenshotController = ScreenshotController();

  //   // Ensure the scrollable widget is laid out before calculating dimensions
  //   // await Future.delayed(Duration(milliseconds: 100));

  //   // Calculate the total height of the scrollable content
  //   double totalHeight = scrollController.position.maxScrollExtent +
  //       scrollController.position.viewportDimension;

  //   // Capture the widget offscreen
  //   final Uint8List? imageBytes = await screenshotController.captureFromWidget(
  //     widget,
  //     context: context,
  //     pixelRatio: pixelRatio,
  //     targetSize: Size(targetWidth, totalHeight),
  //   );

  //   // if image capture successfully
  //   if (imageBytes != null) {
  //     fileName =
  //         fileName + "_" + DateTime.now().millisecondsSinceEpoch.toString();

  //     final String? imagePath =
  //         await saveImageMethodChannel(imageBytes, fileName);

  //     if (imagePath != null) {
  //       print("Image path from Method Channel: $imagePath");

  //       if (option == RECEIPT_DOWNLOAD_OPTION.DOWNLOAD.index) {
  //         await openImageMethodChannel(imagePath);
  //       } else if (option == RECEIPT_DOWNLOAD_OPTION.SHARE.index) {
  //         await shareImageFromUri(imagePath);
  //       }
  //     }
  //   } else {
  //     showSnackBar(
  //         message: 'failed_to_capture_image'.tr,
  //         type: SnackbarType.Failed.index);
  //   }
  // }

  /// Save or share pre-rendered PNG bytes (from [ReceiptRenderer.render]).
  ///
  /// Unlike [generateImageFromWidget] this takes raw bytes directly — no widget
  /// tree / screenshot — so the output is exactly the thermal-print PNG.
  ///
  /// Reuses [createFile], GAL (save), [openFile]/[scanFile] (open) and
  /// [shareFile] (share) depending on [option].
  static Future<void> saveOrSharePngBytes({
    required Uint8List bytes,
    required String fileName,
    required int option,
  }) async {
    final File file = await createFile(
      fileName: fileName,
      imageBytes: bytes,
      extension: '.png',
    );

    if (await file.exists()) {
      if (option == RECEIPT_DOWNLOAD_OPTION.DOWNLOAD.index) {
        try {
          await Gal.putImage(
            file.path,
            album: AppConstants.RECEIPT_IMAGE_ALBUM_NAME,
          );
          await openFile(file: file);
          await scanFile(file.uri.toString());
        } on GalException catch (e) {
          showSnackBar(
            message: e.type.message,
            type: SnackbarType.Failed.index,
          );
        }
      } else if (option == RECEIPT_DOWNLOAD_OPTION.SHARE.index) {
        await shareFile(file: file, text: fileName, title: 'share_text'.tr);
      }
    } else {
      showSnackBar(
        message: 'failed_to_create_file'.tr,
        type: SnackbarType.Failed.index,
      );
    }
  }

  /// Create a file as per fileName and image bytes.
  static Future<File> createFile({
    required String fileName,
    required Uint8List imageBytes,
    String extension = '.jpg',
  }) async {
    final String directory = (await getApplicationDocumentsDirectory()).path;
    final String filePath =
        '$directory/$fileName'
        '_'
        '${DateTime.now().microsecondsSinceEpoch.toString()}$extension';
    final File file = File(filePath);

    await file.writeAsBytes(imageBytes);

    return file;
  }

  /// Save the image to gallery and open it.
  ///
  /// This function uses Gallery_Saver to save image.
  ///
  /// OpenFileX to open image.
  ///
  /// We are trying not to use Gallery_Saver as it is not maintained.
  ///
  /// it has a dependency on http 0.13 package for which we cannot update
  /// the http package to latest version.
  // static Future<void> saveImage(
  //     {required String filePath,
  //     String albumName = AppConstants.RECEIPT_IMAGE_ALBUM_NAME}) async {
  //   if (!filePath.isNullOrEmpty()) {
  //     await GallerySaver.saveImage(filePath, albumName: albumName)
  //         .then((value) {
  //       OpenFilex.open(filePath);
  //     }).catchError((onError) {
  //       showSnackBar(
  //           message: 'failed_to_save_image'.tr,
  //           type: SnackbarType.Failed.index);
  //     });
  //   }
  // }

  /// Save the Image to gallery using Image_Gallery_Saver plugin and open it.
  // static Future<void> saveImageToGalley(
  //     {required String fileName, required Uint8List imageBytes}) async {
  //   final result = await ImageGallerySaver.saveImage(imageBytes,
  //       name: fileName, quality: 100);

  //   // Check if the image was saved successfully
  //   if (result['isSuccess'] == true && result['filePath'] != null) {
  //     final filePath = result['filePath'];
  //     print('Image saved successfully at: $filePath');

  //     // Open the saved image using OpenFilex
  //     await openImage(file: filePath);
  //   } else {
  //     showSnackBar(
  //       message: 'failed_to_save_image'.tr,
  //       type: SnackbarType.Failed.index,
  //     );
  //   }
  // }

  /// Function to open an file using OpenFilex plugin.
  static Future<void> openFile({required File file}) async {
    await OpenFilex.open(file.path).then((OpenResult result) {
      if (result.type == ResultType.noAppToOpen) {
        showSnackBar(
          message: 'no_app_to_open_file'.tr,
          type: SnackbarType.Failed.index,
        );
      } else if (result.type == ResultType.fileNotFound) {
        showSnackBar(
          message: 'file_does_not_exists'.tr,
          type: SnackbarType.Failed.index,
        );
      } else if (result.type == ResultType.permissionDenied) {
        showSnackBar(
          message: 'permission_denied'.tr,
          type: SnackbarType.Failed.index,
        );
      } else if (result.type == ResultType.error) {
        showSnackBar(
          message: 'something_went_wrong'.tr,
          type: SnackbarType.Failed.index,
        );
      }
    });
  }

  /// Share generated image.
  ///
  /// Delete the file after share.
  static Future<void> shareFile({
    required File file,
    String text = '',
    String title = '',
  }) async {
    await SharePlus.instance
        .share(
          ShareParams(
            files: [XFile(file.path)],
            text: text,
            title: title,
            previewThumbnail: XFile(file.path),
          ),
        )
        .then((ShareResult result) async {
          if (result.status == ShareResultStatus.success) {
            await file.delete();
          }
        });
  }

  /// Sometimes, the media scanner does not pick up new files immediately.
  ///
  /// You can force the media scanner to scan the new file by sending a broadcast:
  static Future<void> scanFile(String fileUri) async {
    await Process.run('am', [
      'broadcast',
      '-a',
      'android.intent.action.MEDIA_SCANNER_SCAN_FILE',
      '-d',
      fileUri,
    ]);
  }

  static const _channel = MethodChannel(
    '${AppConstants.APP_PACKAGE_NAME}/image_service',
  );

  // Method to save the image using Method Channel
  static Future<String?> saveImageMethodChannel(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      final String? imagePath = await _channel.invokeMethod('saveImage', {
        'imageBytes': bytes,
        'fileName': fileName,
      });
      return imagePath;
    } catch (e) {
      print("Error saving image: $e");
      return null;
    }
  }

  // Method to open the image from image absolute path using Method channel
  static Future<void> openImageMethodChannel(String imagePath) async {
    try {
      await _channel.invokeMethod('openImage', {'imagePath': imagePath});
    } catch (e) {
      print("Error opening image: $e");
    }
  }

  // Method to share the image from image absolute path using Method Channel
  static Future<void> shareImageMethodChannel(String imagePath) async {
    try {
      await _channel.invokeMethod('shareImage', {'imagePath': imagePath});
    } catch (e) {
      print("Error sharing image: $e");
    }
  }

  /// Share Image from Uri
  static Future<void> shareImageFromUri(String contentUri) async {
    try {
      final filePath = await getFilePathFromUri(contentUri);
      if (filePath != null) {
        print("from uri to absolute file path: $filePath");
        final XFile xFile = XFile(filePath);
        await SharePlus.instance.share(
          ShareParams(files: [xFile], previewThumbnail: xFile),
        );
      } else {
        print('File path could not be resolved');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  /// Get File Path from Uri using Method Channel
  static Future<String?> getFilePathFromUri(String contentUri) async {
    try {
      final String? filePath = await _channel.invokeMethod('getFilePath', {
        'uri': contentUri,
      });
      return filePath;
    } on PlatformException catch (e) {
      print('Failed to get file path: ${e.message}');
      return null;
    }
  }
}
