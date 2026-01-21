import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CustomImageView extends StatelessWidget {
  const CustomImageView({
    super.key,
    this.url,
    this.asset,
    this.icon,
    this.width,
    this.height,
    this.size,
    this.fit = BoxFit.contain,
    this.color,
    this.borderRadius,
    this.backgroundColor,
    this.placeholder,
    this.errorWidget,
  });

  final String? url;
  final String? asset;
  final IconData? icon;

  final double? width;
  final double? height;
  final double? size;
  final BoxFit fit;
  final Color? color;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;

  final Widget? placeholder;
  final Widget? errorWidget;

  @override
  Widget build(BuildContext context) {
    final double resolvedSize = size ?? width ?? height ?? 24;

    Widget child;

    if (url != null && url!.isNotEmpty) {
      child = CachedNetworkImage(
        imageUrl: url!,
        width: width ?? resolvedSize,
        height: height ?? resolvedSize,
        fit: fit,
        color: color,
        placeholder: (_, _) =>
            placeholder ??
            SizedBox(
              width: resolvedSize,
              height: resolvedSize,
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 1.5),
              ),
            ),
        errorWidget: (_, _, _) {
          return errorWidget ??
              Icon(Icons.broken_image, size: resolvedSize, color: Colors.grey);
        },
      );
    } else if (asset != null && asset!.isNotEmpty) {
      child = Image.asset(
        asset!,
        width: width ?? resolvedSize,
        height: height ?? resolvedSize,
        fit: fit,
        color: color,
        filterQuality: FilterQuality.low,
        errorBuilder: (context, error, stackTrace) {
          return errorWidget ??
              Icon(Icons.broken_image, size: resolvedSize, color: Colors.grey);
        },
      );
    } else if (icon != null) {
      child = Icon(
        icon,
        size: resolvedSize,
        color: color ?? Theme.of(context).iconTheme.color,
      );
    } else {
      child = SizedBox(
        width: resolvedSize,
        height: resolvedSize,
        child: const Icon(Icons.image_not_supported),
      );
    }

    if (borderRadius != null || backgroundColor != null) {
      child = ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.zero,
        child: Container(
          color: backgroundColor,
          alignment: Alignment.center,
          child: child,
        ),
      );
    }

    return child;
  }
}
