import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../controller/fund_transfer_controller.dart';
import '../../../../helper/colors_utils.dart';
import '../../../../helper/route_helper.dart';
import '../../../../helper/ui_utils.dart';
import '../../../../models/fund_transfer/bank_account_response_model.dart';
import '../../../../models/fund_transfer/bank_info_model.dart';
import '../../../../util/dimensions.dart';
import '../../../commonComponents/bank_header_card.dart';
import '../../../commonComponents/custom_app_bar.dart';
import '../../../commonComponents/footer_button.dart';

class FundTransferBankInfoScreen extends StatefulWidget {
  const FundTransferBankInfoScreen({super.key});

  @override
  State<FundTransferBankInfoScreen> createState() =>
      _FundTransferBankInfoScreen();
}

class _FundTransferBankInfoScreen extends State<FundTransferBankInfoScreen> {
  final FundTransferController controller = Get.find<FundTransferController>();

  BankInfoModel? bank;

  @override
  void initState() {
    super.initState();

    bank = controller.selectedBank;

    // The controller can be rebuilt without a selection (process death,
    // deep link). Go back to the list rather than dereferencing null.
    if (bank == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offNamed(RouteHelper.getFundTransferScreenRoute());
      });
      return;
    }

    // Fetched once here, not from a FutureBuilder inside build(), which
    // refired the request on every rebuild.
    controller.fetchBankAccountList();
  }

  @override
  Widget build(BuildContext context) {
    final BankInfoModel? selected = bank;

    if (selected == null) {
      return Scaffold(
        appBar: CustomAppBar(title: 'fund_transfer'.tr),
        body: const SizedBox.shrink(),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(title: 'fund_transfer'.tr),
      body: Padding(
        padding: EdgeInsets.only(
          left: AppLeftPadding,
          right: AppRightPadding,
          top: AppRightPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BankHeaderCard(logoUrl: selected.logo, bankName: selected.bankName),
            SpaceVerticalMedium(),
            _buildNewAccountSection(),
            SpaceVerticalMedium(),
            Expanded(child: _buildAccountListSection()),
          ],
        ),
      ),
    );
  }

  Widget _buildNewAccountSection() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'generic_text_linked_accounts'.tr,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
          ),
          SpaceVerticalMedium(),
          SizedBox(
            height: 50,
            child: FooterButton(
              title: 'link_bank_account'.tr,
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              onPress: () => Get.toNamed(
                RouteHelper.getFundTransferLinkAccountScreenRoute(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountListSection() {
    return Obx(() {
      if (controller.isAccountListLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.accountListError.value.isNotEmpty) {
        return _buildErrorSection(controller.accountListError.value);
      }

      if (controller.bankAccountList.isEmpty) {
        return _buildEmptyAccountsSection();
      }

      return _buildSavedAccountsSection();
    });
  }

  Widget _buildSavedAccountsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'saved_accounts'.tr,
          style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_LARGE,
            fontWeight: FontWeight.w600,
          ),
        ),
        SpaceVerticalSmall(),
        horizontalLine(),
        SpaceVerticalMedium(),
        Expanded(
          child: RefreshIndicator.adaptive(
            onRefresh: controller.fetchBankAccountList,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              itemCount: controller.bankAccountList.length,
              separatorBuilder: (_, _) =>
                  SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
              itemBuilder: (context, index) {
                final account = controller.bankAccountList[index];
                return _AccountItem(
                  key: ValueKey(account.accountNumber),
                  accountNumber: account.accountNumber ?? '',
                  accountHolderName: account.accountName ?? '',
                  onTap: () => _onSavedAccountTap(account),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _onSavedAccountTap(BankAccountResponseModel account) {
    controller.selectSavedAccount(account);
    Get.toNamed(RouteHelper.getFundTransferAmountInputScreenRoute());
  }

  Widget _buildEmptyAccountsSection() {
    return _buildNoticeSection(
      message: 'no_saved_accounts_found'.tr,
      icon: Icons.info_outline,
      color: Colors.orange,
    );
  }

  Widget _buildErrorSection(String message) {
    return _buildNoticeSection(
      message: message,
      icon: Icons.warning_amber_rounded,
      color: ErrorColor,
      onRetry: controller.fetchBankAccountList,
    );
  }

  Widget _buildNoticeSection({
    required String message,
    required IconData icon,
    required Color color,
    Future<void> Function()? onRetry,
  }) {
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadiusMedium,
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            SpaceHorizontalMedium(),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: () => onRetry(),
                child: Text('retry'.tr, style: TextStyle(color: color)),
              ),
          ],
        ),
      ),
    );
  }
}

class _AccountItem extends StatelessWidget {
  const _AccountItem({
    super.key,
    required this.accountNumber,
    required this.accountHolderName,
    required this.onTap,
  });

  final String accountNumber;
  final String accountHolderName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: PrimaryColor.withValues(alpha: 0.1),
      highlightColor: PrimaryColor.withValues(alpha: 0.1),
      borderRadius: BorderRadiusMedium,
      child: Container(
        padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
        decoration: BoxDecoration(
          borderRadius: BorderRadiusMedium,
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: PrimaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadiusMedium,
              ),
              child: Icon(Icons.account_balance, size: 24, color: PrimaryColor),
            ),
            SpaceHorizontalMedium(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${"account_number".tr}: $accountNumber",
                    style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SpaceVerticalVerySmall(),
                  Text(
                    "${"account_name".tr}: $accountHolderName",
                    style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}
