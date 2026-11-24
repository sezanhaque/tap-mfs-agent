import 'package:flutter/material.dart';

import 'kit_divider.dart';
import 'kit_tokens.dart';

/// The chrome every titled bottom sheet shares: title, an optional close
/// button at the top right, a divider, then [child]. Merchant's
/// `AppSheetScaffold` (its `showAppSheetScaffold` helper is not used here).
///
/// [child] sits in a `Flexible`: content that fits is unchanged, and content
/// taller than the sheet's cap gets a bounded height, so a scrollable child
/// scrolls instead of overflowing. [child] also gets a `Material` of its
/// own, clipped to its area, so a `ListTile`'s ink never shows under the
/// title and divider.
class KitSheetScaffold extends StatelessWidget {
  const KitSheetScaffold({
    required this.title,
    required this.child,
    super.key,
    this.showCloseButton = false,
    this.closeTooltip,
  });

  final String title;
  final Widget child;

  /// A close icon at the top right that pops the sheet with no value.
  final bool showCloseButton;

  /// Read out and shown on long press for the close button.
  final String? closeTooltip;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final titleText = Text(title, style: textTheme.titleMedium);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KitSpacing.ml,
          vertical: KitSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showCloseButton)
              Row(
                children: [
                  Expanded(child: titleText),
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    tooltip: closeTooltip,
                    icon: const Icon(Icons.close_rounded),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              )
            else
              titleText,
            KitSpacing.spaceVerticalVerySmall,
            const KitDivider(height: 16, thickness: 0.3),
            KitSpacing.spaceVerticalVerySmall,
            Flexible(
              child: Material(
                type: MaterialType.transparency,
                clipBehavior: Clip.hardEdge,
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
