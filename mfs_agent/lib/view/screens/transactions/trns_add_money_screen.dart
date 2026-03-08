import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controller/add_money_controller.dart';
import '../../../helper/colors_utils.dart';
import '../../../helper/route_helper.dart';
import '../../../helper/ui_utils.dart';
import '../../../util/dimensions.dart';
import '../../../util/image_constants.dart';
import '../../commonComponents/custom_app_bar.dart';
import '../../commonComponents/footer_button.dart';

class TrnsAddMoneyScreen extends StatefulWidget {
  const TrnsAddMoneyScreen({super.key});

  @override
  State<TrnsAddMoneyScreen> createState() => _TrnsAddMoneyScreenState();
}

class _TrnsAddMoneyScreenState extends State<TrnsAddMoneyScreen> {
  final controller = Get.find<AddMoneyController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.resetState();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(title: 'add_money'.tr),
      body: Padding(
        padding: EdgeInsets.only(
          left: AppLeftPadding,
          right: AppRightPadding,
          top: AppRightPadding,
        ),
        child: Column(
          children: [
            _buildBankInfoSection(),
            SpaceVerticalMedium(),
            _buildNewAccountSection(),
            SpaceVerticalMedium(),
            _buildAccountListSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildBankInfoSection() {
    return Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                ImageConstants.TBL_LOGO,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.account_balance,
                    size: 32,
                    color: PrimaryColor,
                  );
                },
              ),
            ),
          ),
          SizedBox(width: Dimensions.PADDING_SIZE_DEFAULT),
          Expanded(
            child: Text(
              'trust_bank'.tr,
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewAccountSection() {
    return Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadiusMedium,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'enter_your_trust_bank_account_details'.tr,
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              color: Colors.black87,
            ),
          ),
          SpaceVerticalMedium(),
          SizedBox(
            height: 50,
            child: FooterButton(
              title: 'new_account'.tr,
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              onPress: () =>
                  Get.toNamed(RouteHelper.getAddMoneyAccountInputScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountListSection() {
    return FutureBuilder(
      future: controller.fetchAccountList(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Flexible(child: Center(child: CircularProgressIndicator()));
        } else if (controller.savedAccounts.isEmpty) {
          return _buildEmptyAccountsSection();
        } else {
          return _buildSavedAccountsSection(controller);
        }
      },
    );
  }

  Widget _buildSavedAccountsSection(AddMoneyController controller) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'saved_accounts'.tr,
                style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SpaceVerticalSmall(),
          horizontalLine(),
          SpaceVerticalMedium(),
          Expanded(
            child: RefreshIndicator.adaptive(
              onRefresh: () async => await controller.fetchAccountList(),
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final account = controller.savedAccounts[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: Dimensions.PADDING_SIZE_SMALL,
                        ),
                        child: _buildAccountItem(
                          accountNumber: account.accountNumber ?? '',
                          accountHolderName: account.accountName ?? '',
                          onTap: () {
                            controller.setAccountDetails(
                              accNumber: account.accountNumber ?? '',
                              accHolderName: account.accountName ?? '',
                            );
                            Get.toNamed(
                              RouteHelper.getAddMoneyAmountEntryScreen(),
                            );
                          },
                        ),
                      );
                    }, childCount: controller.savedAccounts.length),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountItem({
    required String accountNumber,
    required String accountHolderName,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      splashColor: PrimaryColor.withValues(alpha: 0.1),
      highlightColor: PrimaryColor.withValues(alpha: 0.1),
      borderRadius: BorderRadiusMedium,
      child: Container(
        padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
        decoration: BoxDecoration(
          borderRadius: BorderRadiusMedium,
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[200],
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
                      color: Colors.black87,
                    ),
                  ),
                  SpaceVerticalVerySmall(),
                  Text(
                    "${"account_name".tr}: $accountHolderName",
                    style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyAccountsSection() {
    return Container(
      height: 60,
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadiusMedium,
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.orange[700],
            size: 24,
          ),
          SpaceHorizontalMedium(),
          Text(
            'no_saved_accounts_found'.tr,
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w600,
              color: Colors.orange[700],
            ),
          ),
        ],
      ),
    );
  }
}
