import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../controller/fund_transfer_controller.dart';
import '../../../../helper/route_helper.dart';
import '../../../../helper/ui_utils.dart';
import '../../../commonComponents/bank_logo.dart';
import '../../../commonComponents/custom_app_bar.dart';
import '../../../commonComponents/search_bar_widget.dart';

class FundTransferScreen extends StatefulWidget {
  const FundTransferScreen({super.key});

  @override
  State<FundTransferScreen> createState() => _FundTransferScreenState();
}

class _FundTransferScreenState extends State<FundTransferScreen> {
  final FundTransferController controller = Get.find<FundTransferController>();

  @override
  void initState() {
    super.initState();
    controller.prepareScreen();
  }

  @override
  Widget build(BuildContext context) {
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
            SearchBarWidget(
              headerText: "fund_transfer".tr,
              textEditingController: controller.searchController,
              hintText: "search_institution_name".tr,
              onChange: controller.onSearchChanged,
            ),
            Expanded(
              child: Obx(() {
                if (controller.isBankListLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.filteredBankList.isEmpty) {
                  return Center(child: Text("data_not_found".tr.toUpperCase()));
                }

                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: controller.filteredBankList.length,
                  itemBuilder: (context, index) {
                    final bankInfo = controller.filteredBankList[index];

                    return ListTile(
                      key: ValueKey(bankInfo.bankCode),
                      contentPadding: EdgeInsets.zero,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadiusMedium,
                      ),
                      title: Text(bankInfo.bankName),
                      trailing: const Icon(
                        Icons.arrow_forward,
                        color: Colors.green,
                      ),
                      leading: BankLogo(logoUrl: bankInfo.logo),
                      onTap: () {
                        controller.selectBank(bankInfo);
                        Get.toNamed(
                          RouteHelper.getFundTransferBankInfoScreenRoute(),
                        );
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
