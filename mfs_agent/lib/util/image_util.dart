import 'dart:io';
import 'dart:typed_data';

import 'package:exif/exif.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class ImageUtil {
  static int getOriginX(int initialX, int width, {bool inverted = true}) {
    int value;

    if (inverted) {
      value = (initialX * width) ~/ 1920;
    } else {
      value = (initialX * width) ~/ 1080;
    }

    print("Calculated OriginX => $value");
    return value;
  }

  static int getOriginY(int initialY, int height, {bool inverted = true}) {
    int value;

    if (inverted) {
      value = (initialY * height) ~/ 1080;
    } else {
      value = (initialY * height) ~/ 1920;
    }

    print("Calculated OriginY => $value");
    return value;
  }

  static int getNewWidth(int initialWidth, int width, {bool inverted = true}) {
    int value;

    if (inverted) {
      value = (initialWidth * width) ~/ 1920;
    } else {
      value = (initialWidth * width) ~/ 1080;
    }

    print("Calculated New Width => $value");
    return value;
  }

  static int getNewHeight(
    int initialHeight,
    int height, {
    bool inverted = true,
  }) {
    int value;

    if (inverted) {
      value = (initialHeight * height) ~/ 1080;
    } else {
      value = (initialHeight * height) ~/ 1920;
    }

    print("Calculated New height => $value");
    return value;
  }

  Future<File> fixExifRotation(String imagePath) async {
    final originalFile = File(imagePath);
    Uint8List imageBytes = await originalFile.readAsBytes();
    final originalImage = img.decodeImage(imageBytes)!;

    // Extract EXIF data to determine the orientation
    final Map<String, IfdTag> data = await readExifFromBytes(imageBytes);

    // Default angle is 0 (no rotation)
    int angle = 0;

    // Check for EXIF orientation (0x0112) which indicates the rotation
    if (data.isNotEmpty && data.containsKey('Orientation')) {
      final orientation = data['Orientation']?.values.firstAsInt();

      switch (orientation) {
        case 3:
          angle = 180; // Rotate 180 degrees
          break;
        case 6:
          angle = 90; // Rotate 90 degrees clockwise
          break;
        case 8:
          angle = -90; // Rotate 90 degrees counterclockwise (270 degrees)
          break;
        default:
          angle = 0; // No rotation needed
      }
    }

    // If no rotation is necessary, return the original file
    if (angle == 0) {
      return originalFile;
    }

    // Rotate the image
    final fixedImage = img.copyRotate(originalImage, angle: angle);

    // Save the rotated image to a temporary file
    final tempDir = await getTemporaryDirectory();
    final rotatedFile = File('${tempDir.path}/rotated_image.jpg');
    await rotatedFile.writeAsBytes(img.encodeJpg(fixedImage));

    return rotatedFile;
  }
}
