import 'package:flutter/material.dart';

import '../../helper/ui_utils.dart';
import '../../util/dimensions.dart';
import 'bank_logo.dart';

/// Logo + bank name card shown at the top of every fund transfer step.
///
/// Replaces four near-identical private `_buildBankInfoSection()` copies.
class BankHeaderCard extends StatelessWidget {
  const BankHeaderCard({
    super.key,
    required this.logoUrl,
    required this.bankName,
  });

  final String logoUrl;
  final String bankName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadiusMedium,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          BankLogo(logoUrl: logoUrl, width: 52, height: 52),
          SizedBox(width: Dimensions.PADDING_SIZE_DEFAULT),
          Expanded(
            child: Text(
              bankName,
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.titleMedium?.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
