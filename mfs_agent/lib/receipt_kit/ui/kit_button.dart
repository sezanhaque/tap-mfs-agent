import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'kit_tokens.dart';

/// Merchant `ButtonSize.small()`, plus [compact]: drawn as small as its
/// content (the dialog's Close), still a 48 dp tap target; and [block]: fills
/// its parent with square corners, so a pressed cell between dividers
/// highlights as one block (the receipt action bar).
enum KitButtonSize { small, compact, block }

/// Haptic played on press; Merchant's `ButtonHaptic`, trimmed to what is used.
enum KitButtonHaptic {
  none,
  light;

  Future<void> play() => switch (this) {
    none => Future<void>.value(),
    light => HapticFeedback.lightImpact(),
  };
}

/// Small button on Material buttons, standing in for Merchant's 868-line
/// `CustomButton`. Only the constructors and params the module uses:
/// `outline` / `text`, [size], [haptic], [isLoading], [isDisabled], prefix /
/// suffix icons, [customColor] and [semanticLabel] (defaults to [text]).
/// Tap target is at least 48 dp.
class KitButton extends StatelessWidget {
  const KitButton.outline({
    required this.text,
    required this.onPressed,
    super.key,
    this.size = KitButtonSize.small,
    this.haptic = KitButtonHaptic.none,
    this.isLoading = false,
    this.isDisabled = false,
    this.prefixIcon,
    this.suffixIcon,
    this.customColor,
    this.semanticLabel,
  }) : _outlined = true;

  const KitButton.text({
    required this.text,
    required this.onPressed,
    super.key,
    this.size = KitButtonSize.small,
    this.haptic = KitButtonHaptic.none,
    this.isLoading = false,
    this.isDisabled = false,
    this.prefixIcon,
    this.suffixIcon,
    this.customColor,
    this.semanticLabel,
  }) : _outlined = false;

  final String text;
  final VoidCallback? onPressed;
  final KitButtonSize size;
  final KitButtonHaptic haptic;
  final bool isLoading;
  final bool isDisabled;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Color? customColor;
  final String? semanticLabel;
  final bool _outlined;

  @override
  Widget build(BuildContext context) {
    final enabled = !isDisabled && !isLoading && onPressed != null;
    final color = customColor;
    final compact = size == KitButtonSize.compact;
    final block = size == KitButtonSize.block;
    final style = ButtonStyle(
      // Agent's theme fills every TextButton white; Merchant's are transparent.
      backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
      minimumSize: WidgetStatePropertyAll(
        compact ? Size.zero : const Size(48, 48),
      ),
      padding: switch (size) {
        KitButtonSize.compact => const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        ),
        KitButtonSize.block => const WidgetStatePropertyAll(EdgeInsets.zero),
        KitButtonSize.small => null,
      },
      shape: block
          ? const WidgetStatePropertyAll(RoundedRectangleBorder())
          : _outlined
          ? const WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: KitBorders.button),
            )
          : null,
      // Set here: Agent's theme would draw the outline black.
      side: _outlined
          ? WidgetStateProperty.resolveWith(
              (states) => BorderSide(
                color: states.contains(WidgetState.disabled)
                    ? KitColors.outlineVariant
                    : color ?? KitColors.primary,
              ),
            )
          : null,
      // Keeps the hit area at 48 dp even when compact draws smaller.
      tapTargetSize: MaterialTapTargetSize.padded,
      foregroundColor: _outlined
          ? WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled)
                  ? KitColors.suvaGray
                  : color ?? KitColors.primary,
            )
          : color == null
          ? null
          : WidgetStatePropertyAll(color),
    );
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (prefixIcon != null && !isLoading) ...[
          prefixIcon!,
          const SizedBox(width: 6),
        ],
        if (isLoading)
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          Flexible(
            child: Text(
              text,
              style: _outlined
                  ? const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)
                  : null,
            ),
          ),
        if (suffixIcon != null && !isLoading) ...[
          const SizedBox(width: 6),
          suffixIcon!,
        ],
      ],
    );
    void press() {
      haptic.play();
      onPressed!();
    }

    final Widget button = _outlined
        ? OutlinedButton(
            style: style,
            onPressed: enabled ? press : null,
            child: child,
          )
        : TextButton(
            style: style,
            onPressed: enabled ? press : null,
            child: child,
          );

    return Semantics(
      label: semanticLabel ?? text,
      button: true,
      enabled: enabled,
      onTap: enabled ? press : null,
      excludeSemantics: true,
      child: block ? SizedBox.expand(child: button) : button,
    );
  }
}
