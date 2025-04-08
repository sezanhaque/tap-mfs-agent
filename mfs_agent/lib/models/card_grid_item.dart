import 'dart:ui';

class CardGridItem {
  final String title;
  final String? footerText;
  final Color color;
  final String imagePath;
  final VoidCallback onTap;

  CardGridItem({
    required this.title,
    this.footerText,
    required this.color,
    required this.imagePath,
    required this.onTap,
  });
}
