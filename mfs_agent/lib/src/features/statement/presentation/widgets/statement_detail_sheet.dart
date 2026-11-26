import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/receipt_kit/ui/kit_button.dart';
import 'package:agentapp/receipt_kit/ui/kit_divider.dart';
import 'package:agentapp/receipt_kit/ui/kit_sheet_scaffold.dart';
import 'package:agentapp/receipt_kit/ui/kit_tokens.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/src/features/statement/domain/statement_detail_mapper.dart';
import 'package:agentapp/src/features/statement/presentation/widgets/mini_statement_tile.dart';
import 'package:agentapp/src/shared/helpers/agent_receipt_launcher.dart';
import 'package:agentapp/src/shared/helpers/agent_receipt_ports.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/money_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

/// Opens the detail sheet of [item]. The [GenericReceiptShareBloc] comes from
/// [context], which must sit under the screen's provider: the sheet is its own
/// route, and the bloc has to outlive it so a started share ends normally.
Future<void> showStatementDetailSheet(
  BuildContext context, {
  required StatementItem item,
}) {
  final shareBloc = context.read<GenericReceiptShareBloc>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider.value(
      value: shareBloc,
      child: StatementDetailSheet(item: item),
    ),
  );
}

/// The facts of one row and one action: View Receipt for a row with a backend
/// receipt, Share (the generic picture) for any other.
class StatementDetailSheet extends StatelessWidget {
  const StatementDetailSheet({required this.item, super.key});

  final StatementItem item;

  /// Green for money in, red for money out, as the list tile colours it.
  Color? get _amountColor => switch (item.action) {
    StatementActionType.credit => PrimaryColor,
    StatementActionType.debit => ErrorColor,
    StatementActionType.unknown => null,
  };

  StatementDetailLabels get _labels => StatementDetailLabels(
    name: 'name'.tr,
    time: 'time'.tr,
    amount: 'amount'.tr,
    number: 'number'.tr,
    transactionId: 'transaction_id'.tr,
  );

  @override
  Widget build(BuildContext context) {
    final [name, time, amount, number, txId] = mapStatementDetails(
      item,
      labels: _labels,
    );
    final type = item.transactionType.trim();

    return KitSheetScaffold(
      title: type.isEmpty ? '-' : type,
      showCloseButton: true,
      closeTooltip: 'close'.tr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Scrolls on a short screen or at large text; the button stays put.
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _Pair(name, time),
                  const KitDivider(thickness: 0.3),
                  _Pair(amount, number, leftColor: _amountColor),
                  const KitDivider(thickness: 0.3),
                  _TxIdCell(row: txId, copyable: item.txCode.trim().isNotEmpty),
                ],
              ),
            ),
          ),
          KitSpacing.spaceVerticalMedium,
          if (item.isDownloadable)
            KitButton.outline(
              text: 'view_receipt'.tr,
              haptic: KitButtonHaptic.light,
              prefixIcon: const Icon(
                Icons.receipt_long_outlined,
                size: KitIconSizes.xs,
              ),
              onPressed: () => showAgentReceipt(
                transactionId: item.txCode,
                transactionType: item.transactionType,
              ),
            )
          else
            _ShareButton(item: item, labels: _labels),
        ],
      ),
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair(this.left, this.right, {this.leftColor});

  final ReceiptRow left;
  final ReceiptRow right;
  final Color? leftColor;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _Cell(left, valueColor: leftColor)),
        const KitVerticalDivider(thickness: 0.3),
        const SizedBox(width: KitSpacing.ms),
        Expanded(child: _Cell(right)),
      ],
    ),
  );
}

class _Cell extends StatelessWidget {
  const _Cell(this.row, {this.valueColor});

  final ReceiptRow row;

  /// Also makes the value bold: only the amount is coloured.
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      0,
      KitSpacing.ms,
      KitSpacing.sm,
      KitSpacing.ms,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          row.label,
          style: const TextStyle(
            fontSize: Dimensions.FONT_SIZE_SMALL,
            color: SubTextColor,
          ),
        ),
        Text(
          row.value,
          style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_DEFAULT,
            color: valueColor,
            fontWeight: valueColor == null ? null : FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

/// Full width, with a copy icon; a tap copies the ID. Without an ID it is a
/// plain cell.
class _TxIdCell extends StatelessWidget {
  const _TxIdCell({required this.row, required this.copyable});

  final ReceiptRow row;
  final bool copyable;

  Future<void> _copy() async {
    await HapticFeedback.lightImpact();
    await Clipboard.setData(ClipboardData(text: row.value));
    agentShowReceiptMessage(
      'transaction_id_copied'.tr,
      kind: ReceiptMessageKind.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cell = Row(
      children: [
        Expanded(child: _Cell(row)),
        if (copyable)
          const Icon(
            Icons.copy_rounded,
            size: KitIconSizes.xs,
            color: PrimaryColor,
          ),
      ],
    );
    if (!copyable) return cell;
    return Semantics(
      button: true,
      label: '${row.label}, ${row.value}',
      onTap: _copy,
      excludeSemantics: true,
      child: InkWell(
        onTap: _copy,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: cell,
        ),
      ),
    );
  }
}

class _ShareButton extends StatelessWidget {
  const _ShareButton({required this.item, required this.labels});

  final StatementItem item;
  final StatementDetailLabels labels;

  /// `{type} receipt · TrxID {id} · {amount} · {date}`.
  String get _text => 'receipt_share_text'.trArgs([
    item.transactionType,
    item.txCode,
    formatMoney(item.amount),
    MiniStatementTile.formattedDate(item.transactionDate),
  ]);

  void _share(BuildContext buttonContext) {
    final box = buttonContext.findRenderObject() as RenderBox?;
    buttonContext.read<GenericReceiptShareBloc>().add(
      GenericReceiptShareRequested(
        receipt: mapStatementGenericReceipt(
          item,
          labels: labels,
          fallbackTitle: '-',
        ),
        fileNameBase: 'TAP_Receipt_${item.txCode}',
        text: _text,
        // The iPad popover anchor.
        origin: box != null && box.attached && box.hasSize
            ? box.localToGlobal(Offset.zero) & box.size
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<GenericReceiptShareBloc, GenericReceiptShareState>(
        builder: (context, state) => Builder(
          builder: (buttonContext) => KitButton.outline(
            text: 'share'.tr,
            haptic: KitButtonHaptic.light,
            isLoading: state.busy,
            prefixIcon: const Icon(Icons.share_outlined, size: KitIconSizes.xs),
            onPressed: () => _share(buttonContext),
          ),
        ),
      );
}
