import 'package:flutter/material.dart';

/// A themed horizontal divider using [ColorScheme.outlineVariant]; Merchant's
/// `AppDivider`, minus the `thick` / `light` / vertical variants the receipt
/// module never uses.
class KitDivider extends StatelessWidget {
  const KitDivider({
    super.key,
    this.height = 1,
    this.thickness = 1,
    this.indent = 0,
    this.endIndent = 0,
    this.color,
  });

  final double height;
  final double thickness;
  final double indent;
  final double endIndent;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height,
      thickness: thickness,
      indent: indent,
      endIndent: endIndent,
      color: color ?? Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

/// Vertical counterpart of [KitDivider]; Merchant's `AppVerticalDivider`.
class KitVerticalDivider extends StatelessWidget {
  const KitVerticalDivider({super.key, this.width = 1, this.thickness = 1});

  final double width;
  final double thickness;

  @override
  Widget build(BuildContext context) => VerticalDivider(
    width: width,
    thickness: thickness,
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}
