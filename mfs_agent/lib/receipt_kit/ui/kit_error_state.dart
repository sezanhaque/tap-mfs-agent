import 'package:flutter/material.dart';

import 'kit_button.dart';
import 'kit_tokens.dart';

/// Error placeholder with a retry and an optional second action (for example
/// "Open Settings" after a refused permission).
///
/// Every string is already translated; this widget never calls `.tr()`.
class KitErrorState extends StatelessWidget {
  const KitErrorState({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    super.key,
    this.title,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.error_outline_rounded,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;
  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final title = this.title;
    final actionLabel = this.actionLabel;
    final onAction = this.onAction;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: KitIconSizes.body, color: scheme.error),
          KitSpacing.spaceVerticalMedium,
          if (title != null) ...[
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: KitSpacing.sm),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          KitSpacing.spaceVerticalMedium,
          KitButton.outline(
            text: retryLabel,
            size: KitButtonSize.small,
            onPressed: onRetry,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: KitSpacing.sm),
            KitButton.text(text: actionLabel, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}
