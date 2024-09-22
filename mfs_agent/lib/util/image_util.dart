import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_native_image/flutter_native_image.dart';
import 'package:image/image.dart' as img;

class ImageUtil {
  static int getOriginX(int initialX, int width, {bool inverted = true}) {
    int value;

    if (inverted)
      value = (initialX * width) ~/ 1920;
    else
      value = (initialX * width) ~/ 1080;

    print("Calculated OriginX => $value");
    return value;
  }

  static int getOriginY(int initialY, int height, {bool inverted = true}) {
    int value;

    if (inverted)
      value = (initialY * height) ~/ 1080;
    else
      value = (initialY * height) ~/ 1920;

    print("Calculated OriginY => $value");
    return value;
  }

  static int getNewWidth(int initialWidth, int width, {bool inverted = true}) {
    int value;

    if (inverted)
      value = (initialWidth * width) ~/ 1920;
    else
      value = (initialWidth * width) ~/ 1080;

    print("Calculated New Width => $value");
    return value;
  }

  static int getNewHeight(int initialHeight, int height,
      {bool inverted = true}) {
    int value;

    if (inverted)
      value = (initialHeight * height) ~/ 1080;
    else
      value = (initialHeight * height) ~/ 1920;

    print("Calculated New height => $value");
    return value;
  }

  static Future<File> fixExifRotation(String imagePath) async {
    final originalFile = File(imagePath);
    List<int> imageBytes = await originalFile.readAsBytes();
    final originalImage = img.decodeImage(imageBytes as Uint8List)!;

    ImageProperties properties =
        await FlutterNativeImage.getImageProperties(imagePath);

    final height = originalImage.height;
    final width = originalImage.width;

    // Let's check for the image size
    if (height >= width) {
      // I'm interested in portrait photos so
      // I'll just return here
      return originalFile;
    }

    late img.Image fixedImage;

    if (height < width) {
      print('Rotating image necessary');
      // rotate
      if (properties.orientation == ImageOrientation.rotate90) {
        fixedImage = img.copyRotate(originalImage, angle: 90);
      } else if (properties.orientation == ImageOrientation.rotate180) {
        fixedImage = img.copyRotate(originalImage, angle: -90);
      } else {
        fixedImage = img.copyRotate(originalImage, angle: 0);
      }
    }

    // Here you can select whether you'd like to save it as png
    // or jpg with some compression
    // I choose jpg with 100% quality
    final fixedFile =
        await originalFile.writeAsBytes(img.encodeJpg(fixedImage));

    return fixedFile;
  }
}
