import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:get/state_manager.dart';

import '../../helper/colors_utils.dart';
import '../../helper/ui_utils.dart';
import '../../util/dimensions.dart';
import 'amount_tag.dart';

class AmountInputField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final RxString currentBalance;
  final String currencySymbol;
  final double height;
  final List<int> quickAmounts;
  final void Function(int amount)? onQuickAmountTap;

  const AmountInputField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.currentBalance,
    this.currencySymbol = "৳",
    this.height = 176,
    this.quickAmounts = const [100, 500, 1000, 5000],
    this.onQuickAmountTap,
  });

  @override
  State<AmountInputField> createState() => _AmountInputFieldState();
}

class _AmountInputFieldState extends State<AmountInputField> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (widget.focusNode.hasFocus) {
          widget.focusNode.unfocus();
        }
        await Future.delayed(const Duration(milliseconds: 10));
        if (mounted) {
          widget.focusNode.requestFocus();
        }
      },
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          border: Border.all(color: RadiusColor, width: 1),
          borderRadius: BorderRadiusSmall,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.currencySymbol,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_EXTRA_OVER_LARGE,
                        ),
                      ),
                      SpaceHorizontalSmall(),
                      IntrinsicWidth(
                        child: TextField(
                          focusNode: widget.focusNode,
                          controller: widget.controller,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          maxLength: 40,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.]'),
                            ),
                          ],
                          style: TextStyle(
                            fontSize: Dimensions.FONT_SIZE_EXTRA_OVER_LARGE,
                          ),
                          decoration: const InputDecoration(
                            counterText: "",
                            prefixIconConstraints: BoxConstraints(
                              minWidth: 5,
                              minHeight: 5,
                            ),
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SpaceVerticalSmall(),
                  Obx(
                    () => Text(
                      "${'current_balance'.tr}: "
                      "${widget.currencySymbol}${widget.currentBalance.value}",
                    ),
                  ),
                ],
              ),
            ),
            _QuickAmountBar(
              amounts: widget.quickAmounts,
              onTap: (value) {
                widget.controller.text = value.toString();
                widget.controller.selection = TextSelection.collapsed(
                  offset: widget.controller.text.length,
                );
                widget.onQuickAmountTap?.call(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAmountBar extends StatelessWidget {
  final List<int> amounts;
  final ValueChanged<int> onTap;

  const _QuickAmountBar({required this.amounts, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Green100,
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(8),
        bottomRight: Radius.circular(8),
      ),
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: ListView.separated(
          physics: const BouncingScrollPhysics(),
          scrollDirection: Axis.horizontal,
          itemCount: amounts.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, index) {
            return InkWell(
              borderRadius: BorderRadiusMedium,
              splashColor: PrimaryColor.withValues(alpha: 0.15),
              highlightColor: PrimaryColor.withValues(alpha: 0.08),
              onTap: () {
                HapticFeedback.selectionClick();
                onTap(amounts[index]);
              },
              child: AmountTag(amount: amounts[index]),
            );
          },
        ),
      ),
    );
  }
}
