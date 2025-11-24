import 'package:agentapp/controller/statement_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/system_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/statement_model.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_download_button.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/shadowed_dropdown_field.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_svg/svg.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class StatementPage extends StatefulWidget {
  const StatementPage({super.key});

  @override
  StatementPageState createState() => StatementPageState();
}

class StatementPageState extends State<StatementPage> {
  @override
  void initState() {
    super.initState();
    controller.getStatement();
  }

  StatementController controller = Get.find<StatementController>();

  @override
  void dispose() {
    super.dispose();
  }

  /// Widget to get PDF Download button for statement screen
  Widget getDownloadButton({
    required StatementModel item,
    StatementController? controller,
  }) {
    /// Check if the transactionType is in implementedPDFStatement
    /// is so then there will be the PDF Download button
    if (implementedPDFStatement.contains(item.transactionType)) {
      return CustomDownloadButton(
        text: 'download_receipt'.tr.toUpperCase(),
        onPressed: () => controller?.onPDFDownloadButtonPressed(item: item),
      );
    } else if (controller!.checkReceiptConfigData(
      transactionType: item.transactionType,
    )) {
      return CustomDownloadButton(
        text: 'download_receipt'.tr.toUpperCase(),
        onPressed: () => controller.StatementReceipt(
          code: item.transactionType,
          txCode: item.txCode,
        ),
      );
    }
    /// For Dynamic Receipt
    /// Check if transactionType is in Receipt Service
    else if (ReceiptService.isServiceValueImplemented(item.transactionType!)) {
      return CustomDownloadButton(
        text: 'download_receipt'.tr.toUpperCase(),
        onPressed: () {
          Get.toNamed(
            RouteHelper.getReceiptDetailsRoute(),
            arguments: [
              {"transactionId": item.txCode},
              {"transactionType": item.transactionType},
            ],
          );
        },
      );
    } else {
      return SizedBox.shrink();
    }
  }

  Widget getListTile(StatementModel item, StatementController controller) {
    DateTime dateData = DateTime.parse(item.transactionDate!);
    String dateText = controller.isSameDate(dateData)
        ? 'today'.tr
        : DateFormat('dd/MM/yyyy').format(dateData);
    String timeText = DateFormat.jm().format(dateData);
    String? userName = '';
    if (item.actionType == 'DEBIT') {
      userName =
          item.receiverName! +
          (item.receiverNumber != null ? ' (${item.receiverNumber})' : '');
    } else {
      userName = item.senderName != null
          ? item.senderName!
          : item.senderNumber != null
          ? ' (${item.senderNumber})'
          : '';
    }

    return InkWell(
      onTap: () {
        Clipboard.setData(ClipboardData(text: item.txCode ?? ""));
        if (!Get.isSnackbarOpen) {
          showSnackBar(
            message: 'transaction_number_copied'.tr,
            type: SnackbarType.Information.index,
          );
        }
      },
      splashColor: PrimaryColor.withValues(alpha: 0.1),
      highlightColor: PrimaryColor.withValues(alpha: 0.1),
      child: Container(
        padding: EdgeInsets.only(
          left: AppLeftPadding,
          right: AppRightPadding,
          top: 10,
          bottom: 10,
        ),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: RadiusColor)),
        ),
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: item.actionType == 'CREDIT' ? Green100 : GridColor4,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Center(
                child: SvgPicture.asset(
                  item.actionType == 'CREDIT'
                      ? ImageConstants.ARROW_RIGHT_GREEN
                      : ImageConstants.ARROW_LEFT_RED,
                  fit: BoxFit.contain,
                  // height: 30,
                  // width: 30,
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
                    item.transactionType!,
                    style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                  ),
                  Text(
                    userName,
                    style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL + 1,
                      color: SubTextColor,
                    ),
                  ),
                  Text(
                    'Txn No: ${item.txCode!}',
                    style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL + 1,
                      color: SubTextColor,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '৳${item.amount!.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    color: item.actionType == 'CREDIT'
                        ? PrimaryColor
                        : ErrorColor,
                  ),
                ),
                Text(
                  dateText,
                  style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    color: SubTextColor,
                  ),
                  textAlign: TextAlign.end,
                ),
                Text(
                  timeText,
                  style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    color: SubTextColor,
                  ),
                  textAlign: TextAlign.end,
                ),
                SpaceCustom(5.0, 0.0),
                getDownloadButton(item: item, controller: controller),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: GetBuilder<StatementController>(
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(
              title: 'statement'.tr,
              showLeadingIcon: false,
              actionButtons: [],
            ),
            body: controller.isLoading
                ? Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      if (kDebugMode) ManualReceiptWidget(),
                      Expanded(
                        child: ListView.builder(
                          itemCount: controller.statements.length,
                          shrinkWrap: true,
                          physics: AlwaysScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return getListTile(
                              controller.statements[index],
                              controller,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class ManualReceiptWidget extends StatelessWidget {
  ManualReceiptWidget({super.key});

  final StatementController controller = Get.find<StatementController>();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: AppLeftPadding,
        right: AppRightPadding,
        top: 10,
        bottom: 10,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: RadiusColor)),
      ),
      child: FormBuilder(
        key: controller.statementFormKey,
        autovalidateMode: AutovalidateMode.disabled,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: ShadowedDropDownField(
                value: controller.serviceCode,
                validator: FormBuilderValidators.required(
                  errorText: "required".tr,
                ),
                onChange: (val) {
                  controller.serviceCode = val;

                  if (controller
                      .statementFormKey
                      .currentState!
                      .fields['serviceTypeSelector']!
                      .hasError) {
                    controller
                        .statementFormKey
                        .currentState!
                        .fields['serviceTypeSelector']!
                        .reset();
                    controller
                        .statementFormKey
                        .currentState!
                        .fields['serviceTypeSelector']!
                        .didChange(val);
                    controller.update();
                  }
                },
                formControlName: 'serviceTypeSelector',
                list: List<DropdownMenuItem<String>>.from(
                  controller.serviceCodesForDropdown.map(
                    (item) => DropdownMenuItem<String>(
                      value: item,
                      child: Text(item, style: TextStyle(color: Colors.black)),
                    ),
                  ),
                ),
                hintText: 'services'.tr,
                keyboardType: TextInputType.name,
              ),
            ),
            SpaceHorizontalSmall(),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 55,
                child: ShadowedTextField(
                  focusNode: controller.statementTrxIdFocusNode,
                  ctrl: controller.statementTrxIdController,
                  keyboardType: TextInputType.text,
                  autofocus: false,
                  hintText: 'transaction_id'.tr,
                  formControlName: 'transactionId',
                  onChange: (text) => controller.statementTrxId = text,
                  validator: FormBuilderValidators.required(
                    errorText: "required".tr,
                  ),
                ),
              ),
            ),
            SpaceHorizontalSmall(),
            IconButton.outlined(
              onPressed: () {
                FocusScope.of(context).unfocus();
                controller.statementTrxIdFocusNode.unfocus();
                if (controller.statementFormKey.currentState!.validate()) {
                  controller.downloadManualStatement(
                    controller.serviceCode,
                    controller.statementTrxIdController.text,
                  );
                }
              },
              icon: Icon(Icons.download),
              visualDensity: VisualDensity.compact,
              style: OutlinedButton.styleFrom(
                iconColor: PrimaryColor.withValues(alpha: 0.8),
                minimumSize: Size(50, 55),
                backgroundColor: Colors.white,
                side: BorderSide(color: PrimaryColor, width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
