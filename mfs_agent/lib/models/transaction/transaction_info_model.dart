class InfoCellModel {
  final String title;
  final String text;
  final bool enableCopy;

  const InfoCellModel({
    required this.title,
    required this.text,
    this.enableCopy = false,
  });
}
