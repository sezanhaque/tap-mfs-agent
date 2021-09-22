import 'dart:io';

import 'package:image/image.dart';
import 'package:path_provider/path_provider.dart';

class ImageUtil {
  static Future<File> flipImage(Image inputImage) async {
    final Image flippedImage = flip(inputImage, Flip.horizontal);

    Directory appDocDirectory = await getApplicationDocumentsDirectory();

    new Directory(appDocDirectory.path + '/' + 'dir').create(recursive: true)
        // The created directory is returned as a Future.
        .then(
      (Directory directory) async {
        return await File(directory.path + "tapSelfie.png")
            .writeAsBytes(encodePng(flippedImage));
      },
    );
  }
}
