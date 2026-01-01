import 'package:agentapp/controller/add_money_controller.dart';
import 'package:agentapp/controller/home_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class TrnsAddMoneyAmountEntryScreen extends StatefulWidget {
  const TrnsAddMoneyAmountEntryScreen({super.key});

  @override
  State<TrnsAddMoneyAmountEntryScreen> createState() =>
      _TrnsAddMoneyAmountEntryScreenState();
}


class _TrnsAddMoneyAmountEntryScreenState extends State<TrnsAddMoneyAmountEntryScreen> {
  final List<int> quickAmounts = [500, 1000, 2000, 5000, 10000, 20000];
  late final HomeController homeController;
  @override
  void initState() {
    super.initState();
    homeController = Get.find<HomeController>();
    homeController.viewBalance();
    final controller = Get.find<AddMoneyController>();
    if (Get.arguments != null) {
      controller.setAccountDetails(
        accNumber: Get.arguments['accountNumber'] ?? '',
        accHolderName: Get.arguments['accountHolderName'] ?? '',
        accRemarks: Get.arguments['remarks'] ?? '',
      );
    }
    controller.amountTextController.addListener(_validateAmount);
  }

  void _validateAmount() {
    if (!mounted) return;
    Get.find<AddMoneyController>().update();
  }

  @override
  void dispose() {
    Get.find<AddMoneyController>().amountTextController.removeListener(_validateAmount);
    super.dispose();
  }

  Future<void> _onContinuePressed() async {
    final controller = Get.find<AddMoneyController>();
    final amount = double.tryParse(controller.amountTextController.text);
    if (amount == null) {
      Get.snackbar(
        'Error',
        'Please enter a valid amount',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }
    if (amount < controller.minAmount) {
      Get.snackbar(
        'Error',
        'Minimum amount is ${controller.minAmount.toStringAsFixed(2)} BDT',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }
    if (amount > controller.maxAmount) {
      Get.snackbar(
        'Error',
        'Maximum amount is ${controller.maxAmount.toStringAsFixed(2)} BDT',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      return;
    }

    controller.isNextLoading = true;
    try {
      final response = await controller.getAddMoneyCharge();
      if (response.statusCode == 200) {
        // Pass current balance to summary screen
        final homeController = Get.find<HomeController>();
        double currentBalance = double.tryParse(homeController.availableBalance.value) ?? 0.0;
        Get.toNamed(RouteHelper.getAddMoneySummaryScreen(), arguments: {'currentBalance': currentBalance});
      } else {
        Get.snackbar(
          'Error',
          controller.errorMessage.isNotEmpty ? controller.errorMessage : 'Failed to get transaction fee',
          backgroundColor: Colors.red[100],
          colorText: Colors.red[900],
        );
      }
    } finally {
      controller.isNextLoading = false;
    }
  }

  void _setQuickAmount(int amount) {
    final controller = Get.find<AddMoneyController>();
    controller.amountTextController.text = amount.toString();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AddMoneyController>(
      builder: (controller) {
        final isButtonEnabled = controller.validateAmount();
        final amount = controller.amountTextController.text.isEmpty 
            ? '0' 
            : controller.amountTextController.text;

        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: CustomAppBar(title: 'Add Money'),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
                    child: Column(
                      children: [
                        // Bank info and account number card
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20.0),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withAlpha(25),
                                spreadRadius: 1,
                                blurRadius: 10,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.asset(
                                    'assets/image/tbl_thumb.png',
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(
                                        Icons.account_balance,
                                        size: 40,
                                        color: PrimaryColor,
                                      );
                                    },
                                  ),
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'A/C No: ${controller.accountNumber}',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 24),
                        // Amount input section
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          child: Column(
                            children: [
                              // Tap balance text
                              Obx(() {
                                final homeController = Get.find<HomeController>();
                                return Text(
                                  'tap Balance: ৳ ${homeController.availableBalance.value}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w500,
                                  ),
                                );
                              }),
                              SizedBox(height: 24),
                              // Amount input
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '৳ ',
                                    style: TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Flexible(
                                    child: IntrinsicWidth(
                                      child: TextField(
                                        controller: controller.amountTextController,
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly
                                        ],
                                        textAlign: TextAlign.left,
                                        style: TextStyle(
                                          fontSize: 48,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: '0',
                                          hintStyle: TextStyle(
                                            color: Colors.grey[400],
                                            fontSize: 48,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          border: InputBorder.none,
                                          isDense: true,
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 32),
                              // Quick amount buttons
                              GridView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 2.1, // less wide, more height
                                ),
                                itemCount: quickAmounts.length,
                                itemBuilder: (context, index) {
                                  return _buildQuickAmountButton(
                                    quickAmounts[index],
                                    controller,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Bottom button
              Container(
                padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withAlpha(50),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: isButtonEnabled && !controller.isNextLoading
                        ? _onContinuePressed
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PrimaryColor,
                      disabledBackgroundColor: Colors.grey[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      elevation: 0,
                    ),
                    child: controller.isNextLoading
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'PAY ৳ $amount',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 20,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickAmountButton(int amount, AddMoneyController controller) {
    final isSelected = controller.amountTextController.text == amount.toString();
    return OutlinedButton(
      onPressed: () => _setQuickAmount(amount),
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected ? PrimaryColor.withAlpha(25) : Colors.white,
        side: BorderSide(
          color: isSelected ? PrimaryColor : Colors.grey[400]!,
          width: isSelected ? 2 : 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        padding: EdgeInsets.symmetric(vertical: 6), // less vertical padding
      ),
      child: Text(
        '৳ $amount',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: isSelected ? PrimaryColor : Colors.black87,
        ),
      ),
    );
  }
}
