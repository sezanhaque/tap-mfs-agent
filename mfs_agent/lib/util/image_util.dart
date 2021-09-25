class ImageUtil {
  static int getOriginX(int initialX, int width) {
    int value = (initialX * width) ~/ 1920;
    print("Calculated OriginX => $value");
    return value;
  }

  static int getOriginY(int initialY, int height) {
    int value = (initialY * height) ~/ 1080;
    print("Calculated OriginY => $value");
    return value;
  }

  static int getNewWidth(int initialWidth, int width) {
    int value = (initialWidth * width) ~/ 1920;
    print("Calculated New Width => $value");
    return value;
  }

  static int getNewHeight(int initialHeight, int height) {
    int value = (initialHeight * height) ~/ 1080;
    print("Calculated New height => $value");
    return value;
  }
}
