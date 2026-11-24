import 'package:flutter/material.dart';

import '../core/receipt/generic_receipt.dart';
import '../ui/kit_ticket_card.dart';
import '../ui/kit_tokens.dart';
import '../ui/kit_visual.dart';
import '../ui/kit_visual_view.dart';
import 'widgets/receipt_paper_palette.dart';

/// The generic receipt as a picture: a tinted header with a tick and the
/// title, the counterparty card, a ticket with the rows above the perforation
/// and the transaction ID below it, and the Tap logo.
///
/// Never shown on screen: it is mounted offscreen for one capture at a fixed
/// [width]; the height follows the content. Like `AppReceiptPaper` it reads
/// nothing from the app: text scale is pinned, direction is left-to-right,
/// colours are fixed and every text carries a complete style, so it looks the
/// same under a large system font, in dark mode and in any locale.
class GenericReceiptImage extends StatelessWidget {
  const GenericReceiptImage({
    required this.receipt,
    required this.tapLogo,
    super.key,
  });

  static const double width = 380;

  final GenericReceipt receipt;
  final KitVisual tapLogo;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: width,
          child: ColoredBox(
            color: ReceiptPaperPalette.paper,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(title: receipt.title),
                if (receipt.hasParty) _PartyCard(receipt: receipt),
                KitSpacing.spaceVerticalSmall,
                _Ticket(receipt: receipt),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: KitSpacing.xl,
                      bottom: KitSpacing.lg,
                    ),
                    child: KitVisualView(visual: tapLogo, quiet: true),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Complete on its own, so no ambient `DefaultTextStyle` leaks in.
TextStyle _style(
  double size,
  FontWeight weight,
  Color color, {
  double letterSpacing = 0,
}) => TextStyle(
  inherit: false,
  fontFamily: 'Roboto',
  fontSize: size,
  fontWeight: weight,
  color: color,
  letterSpacing: letterSpacing,
);

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [KitColors.whiteIce, ReceiptPaperPalette.paper],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          KitSpacing.lg,
          KitSpacing.xl,
          KitSpacing.lg,
          KitSpacing.ml,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: KitColors.primaryGradient,
              ),
              child: SizedBox.square(
                dimension: KitIconSizes.body,
                child: Icon(
                  Icons.check_rounded,
                  size: KitIconSizes.service,
                  color: ReceiptPaperPalette.paper,
                ),
              ),
            ),
            KitSpacing.spaceVerticalSmall,
            Text(
              title,
              textAlign: TextAlign.center,
              style: _style(24, FontWeight.w700, KitColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}

class _PartyCard extends StatelessWidget {
  const _PartyCard({required this.receipt});

  final GenericReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final name = receipt.displayName;
    final number = receipt.displayNumber;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: KitSpacing.ml),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: KitColors.outlineVariant),
          borderRadius: KitBorders.card,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KitSpacing.md,
            vertical: KitSpacing.ms,
          ),
          child: Row(
            children: [
              _Avatar(initial: name.trim().characters.first.toUpperCase()),
              const SizedBox(width: KitSpacing.ms),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      style: _style(
                        16,
                        FontWeight.w700,
                        ReceiptPaperPalette.value,
                        letterSpacing: 0.15,
                      ),
                    ),
                    if (number.isNotEmpty)
                      Text(
                        number,
                        style: _style(
                          14,
                          FontWeight.w400,
                          KitColors.onSurfaceVariant,
                          letterSpacing: 0.25,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: KitColors.whiteIce,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: KitIconSizes.avatar,
        child: Center(
          child: Text(
            initial,
            style: _style(
              14,
              FontWeight.w700,
              KitColors.primary,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ),
    );
  }
}

/// The rows above the perforation, the transaction ID below it.
class _Ticket extends StatelessWidget {
  const _Ticket({required this.receipt});

  final GenericReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final rows = receipt.rows;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: KitSpacing.ml),
      child: KitTicketCard(
        top: Padding(
          padding: const EdgeInsets.all(KitSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) KitSpacing.spaceVerticalSmall,
                _Line(
                  label: rows[i].label,
                  value: rows[i].displayValue,
                  valueStyle: _style(
                    14,
                    FontWeight.w500,
                    rows[i].value.trim().isEmpty
                        ? KitColors.onSurfaceVariant
                        : ReceiptPaperPalette.value,
                    letterSpacing: 0.25,
                  ),
                ),
              ],
            ],
          ),
        ),
        bottom: Padding(
          padding: const EdgeInsets.all(KitSpacing.md),
          child: _Line(
            label: receipt.txIdLabel,
            value: receipt.txId.trim().isEmpty ? '-' : receipt.txId,
            valueStyle: _style(
              14,
              FontWeight.w700,
              ReceiptPaperPalette.value,
              letterSpacing: 0.25,
            ),
          ),
        ),
      ),
    );
  }
}

/// A label on the left, its value right-aligned; both wrap, the label up to
/// half the line, so a long one of either never overflows.
class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.value,
    required this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
            child: Text(
              label,
              style: _style(
                14,
                FontWeight.w600,
                KitColors.onSurfaceVariant,
                letterSpacing: 0.25,
              ),
            ),
          ),
          const SizedBox(width: KitSpacing.ms),
          Expanded(
            child: Text(value, textAlign: TextAlign.end, style: valueStyle),
          ),
        ],
      ),
    );
  }
}
