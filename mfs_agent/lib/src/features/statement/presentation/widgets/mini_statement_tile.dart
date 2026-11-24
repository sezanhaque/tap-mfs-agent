import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/src/features/statement/domain/statement_detail_mapper.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/util/money_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// One statement row; a tap opens its detail sheet.
class MiniStatementTile extends StatelessWidget {
  const MiniStatementTile({required this.item, required this.onTap, super.key});

  final StatementItem item;
  final VoidCallback onTap;

  /// `dd/MM/yyyy`; an unparseable date is shown raw, never thrown on.
  static String formattedDate(String raw) {
    final text = raw.trim();
    final parsed = DateTime.tryParse(text);
    return parsed == null ? text : DateFormat('dd/MM/yyyy').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final parsed = DateTime.tryParse(item.transactionDate.trim());
    final now = DateTime.now();
    final isToday =
        parsed != null &&
        parsed.year == now.year &&
        parsed.month == now.month &&
        parsed.day == now.day;
    final name = item.counterpartyName.trim();
    final number = displayMsisdn(item.counterpartyNumber);
    final party = number.isEmpty || name.isEmpty
        ? '$name$number'
        : '$name ($number)';
    final credit = item.isCredit;
    const small = TextStyle(
      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL + 1,
      color: SubTextColor,
    );

    return InkWell(
      onTap: onTap,
      splashColor: PrimaryColor.withValues(alpha: 0.1),
      highlightColor: PrimaryColor.withValues(alpha: 0.1),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.fromLTRB(
          AppLeftPadding,
          10,
          AppRightPadding,
          10,
        ),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: RadiusColor)),
        ),
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: credit ? Green100 : GridColor4,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Center(
                child: SvgPicture.asset(
                  credit
                      ? ImageConstants.ARROW_RIGHT_GREEN
                      : ImageConstants.ARROW_LEFT_RED,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SpaceHorizontalSmall(),
            SpaceHorizontalSmall(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.transactionType,
                    style: const TextStyle(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                    ),
                  ),
                  Text(party, style: small),
                  Text('Txn No: ${item.txCode}', style: small),
                ],
              ),
            ),
            // Flexible: at large text sizes the amount wraps instead of
            // pushing the row past the screen.
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatMoney(item.amount),
                    style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      color: credit ? PrimaryColor : ErrorColor,
                    ),
                  ),
                  Text(
                    isToday ? 'today'.tr : formattedDate(item.transactionDate),
                    style: small.copyWith(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    ),
                    textAlign: TextAlign.end,
                  ),
                  if (parsed != null)
                    Text(
                      DateFormat.jm().format(parsed),
                      style: small.copyWith(
                        fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                      ),
                      textAlign: TextAlign.end,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
