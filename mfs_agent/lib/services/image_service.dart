import 'dart:io';

import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

/// Create and open image files.
class ImageService {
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
}
