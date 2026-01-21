import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

import '../../../helper/colors_utils.dart';
import '../../../helper/ui_utils.dart';
import '../../../models/transaction/transaction_info_model.dart';
import '../../../util/date_time_util.dart';
import '../../../util/dimensions.dart';
import '../card.dart';
import '../info_cell.dart';

class TransactionInfoWidget extends StatelessWidget {
  final List<TransactionRow> rows;
  final Widget? customBalanceWidget;
  final EdgeInsetsGeometry padding;
  final String? transactionId;
  final String newBalance;

  const TransactionInfoWidget({
    super.key,
    required this.rows,
    this.customBalanceWidget,
    this.padding = EdgeInsets.zero,
    this.transactionId,
    required this.newBalance,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        children: [
          // Transaction ID row (conditional)
          if (transactionId != null)
            _buildTransactionIdRow(transactionId!)
          else
            const SizedBox.shrink(),

          // Dynamic rows
          ...rows.map(_buildRow),

          SpaceVerticalMedium(),
          // Balance widget
          customBalanceWidget ?? _buildBalanceWidget(),
        ],
      ),
    );
  }

  Widget _buildTransactionIdRow(String transactionId) {
    return Row(
      children: [
        InfoCell(
          title: "transaction_number".tr,
          text: transactionId,
          enableCopy: true,
        ),
        SpaceHorizontalMedium(),
        InfoCell(
          title: "date".tr,
          text: DateTimeUtil.getCurrentDateTime(
            date: DateTime.now(),
            format: DateTimeUtil.DATE_TIME_FORMAT_1,
          ),
        ),
      ],
    );
  }

  Widget _buildRow(TransactionRow row) {
    return Row(
      children: List.generate(
        row.cells.length * 2 - 1, // Cells + spaces between
        (index) {
          if (index.isEven) {
            // Cell index
            final cellIndex = index ~/ 2;
            return InfoCell(
              title: row.cells[cellIndex].title,
              text: row.cells[cellIndex].text,
              enableCopy: row.cells[cellIndex].enableCopy,
            );
          } else {
            // Space between cells
            return SpaceHorizontalMedium();
          }
        },
      ),
    );
  }

  Widget _buildBalanceWidget() {
    return CardWrap(
      cardWidth: double.maxFinite,
      color: COLOR_INPUT_TEXT_BACKGROUND,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Center(
          child: Text(
            "${"new_balance".tr} ৳ $newBalance",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
          ),
        ),
      ),
    );
  }
}

// Supporting models
class TransactionRow {
  final List<InfoCellModel> cells;

  TransactionRow({required this.cells});
}

// Usage example
// TransactionInfoWidget(
//   showTransactionId: true,
//   transactionId: "123456",
//   rows: [
//     TransactionRow(cells: [
//       InfoCellModel(title: "amount".tr, text: "৳ 1000"),
//       InfoCellModel(title: "commission".tr, text: "৳ 50"),
//     ]),
//     TransactionRow(cells: [
//       InfoCellModel(title: "charge".tr, text: "৳ 10"),
//       InfoCellModel(title: "net_amount".tr, text: "৳ 940"),
//     ]),
//   ],
// );
