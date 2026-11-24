import 'package:flutter/material.dart';

/// Module-local copies of the Merchant theme values the receipt kit uses
/// (numbers match Merchant's `AppSpacing` / `AppBorders` / `AppColors` /
/// `AppIconSizes`). Plain doubles: Merchant scales spacing with ScreenUtil
/// `.r`; the kit has no such dependency (shortcut: unscaled, scale here if
/// Agent adopts ScreenUtil).
abstract final class KitSpacing {
  KitSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double ms = 12;
  static const double md = 16;
  static const double ml = 20;
  static const double lg = 24;
  static const double xl = 32;

  static Widget get spaceVerticalVerySmall => const SizedBox(height: xs);
  static Widget get spaceVerticalSmall => const SizedBox(height: ms);
  static Widget get spaceVerticalMedium => const SizedBox(height: md);
  static Widget get spaceVerticalLarge => const SizedBox(height: lg);
}

abstract final class KitBorders {
  KitBorders._();

  /// Merchant `CustomButton`'s corners (8).
  static const BorderRadius button = BorderRadius.all(Radius.circular(8));

  /// Merchant `AppBorders.card` (12).
  static const BorderRadius card = BorderRadius.all(Radius.circular(12));

  /// Merchant `AppBorders.dialog` (24).
  static const BorderRadius dialog = BorderRadius.all(Radius.circular(24));

  /// Merchant `AppBorders.appWrapperTopBorderRadius`.
  static const BorderRadius appWrapperTopBorderRadius = BorderRadius.only(
    topLeft: Radius.circular(40),
    topRight: Radius.circular(40),
  );
}

abstract final class KitColors {
  KitColors._();

  static const primary = Color(0xFF00873E);
  static const whiteIce = Color(0xFFE5F4ED);
  static const suvaGray = Color(0xFF909090);

  /// The light `ColorScheme.fromSeed` roles Merchant's receipt reads from the
  /// theme, fixed here so the picture never does.
  static const onSurfaceVariant = Color(0xFF414941);
  static const outlineVariant = Color(0xFFC1C9BE);

  /// Merchant `AppGradients.primary`.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF22B455), primary],
  );
}

abstract final class KitIconSizes {
  KitIconSizes._();

  static const double xs = 16;
  static const double service = 34;
  static const double avatar = 44;
  static const double body = 56;
}
