import 'package:flutter/material.dart';

import '../../ui/kit_button.dart';
import '../../ui/kit_divider.dart';
import '../app_receipt_actions_config.dart';
import '../app_receipt_strings.dart';
import '../receipt_dialog_cubit.dart';

/// Save | Share | Print, separated by hairline dividers. Hidden actions leave
/// no gap; with every action off the bar renders nothing (B12, §4.5).
///
/// [onShare] gets the Share button's own context so the caller can anchor the
/// iPad popover on it.
class AppReceiptActionBar extends StatelessWidget {
  const AppReceiptActionBar({
    required this.actions,
    required this.strings,
    required this.busy,
    required this.onSave,
    required this.onShare,
    required this.onPrint,
    super.key,
  });

  final ResolvedReceiptActionsConfig actions;
  final ReceiptStrings strings;

  /// The running action; every button is disabled while one runs.
  final ReceiptAction? busy;
  final VoidCallback onSave;
  final void Function(BuildContext buttonContext) onShare;
  final VoidCallback onPrint;

  static const double height = 52;

  @override
  Widget build(BuildContext context) {
    if (!actions.hasAny) return const SizedBox.shrink();

    final buttons = <Widget>[
      if (actions.save)
        _button(
          ReceiptAction.save,
          strings.save,
          Icons.download_rounded,
          (_) => onSave(),
        ),
      if (actions.share)
        _button(
          ReceiptAction.share,
          strings.share,
          Icons.share_outlined,
          onShare,
        ),
      if (actions.print)
        _button(
          ReceiptAction.print,
          strings.print,
          Icons.print_outlined,
          (_) => onPrint(),
        ),
    ];

    return SizedBox(
      height: height,
      child: Row(
        children: [
          for (var i = 0; i < buttons.length; i++) ...[
            if (i > 0) const KitVerticalDivider(thickness: 0.3),
            Expanded(child: buttons[i]),
          ],
        ],
      ),
    );
  }

  Widget _button(
    ReceiptAction action,
    String label,
    IconData icon,
    void Function(BuildContext) onPressed,
  ) => Builder(
    builder: (buttonContext) => KitButton.text(
      text: label,
      size: KitButtonSize.block,
      haptic: KitButtonHaptic.light,
      isLoading: busy == action,
      isDisabled: busy != null && busy != action,
      prefixIcon: Icon(icon, size: 18),
      onPressed: () => onPressed(buttonContext),
    ),
  );
}
