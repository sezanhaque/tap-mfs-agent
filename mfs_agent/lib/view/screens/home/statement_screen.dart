import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mfs_agent/controller/statement_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/models/statement_model.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/common_appbar.dart';

class StatementPage extends StatelessWidget {
  StatementPage({Key key}) : super(key: key);
  List<StatementModel> statements = [];
  bool isLoading = false;

  bool isSameDate(DateTime other) {
    var currentDate = DateTime.now();
    return currentDate.year == other.year &&
        currentDate.month == other.month &&
        currentDate.day == other.day;
  }

  Widget ListTile(StatementModel item) {
    DateTime dateData = DateTime.parse(item.transactionDate);
    String dateText = '';
    if (isSameDate(dateData)) {
      dateText = 'today'.tr + ', ${DateFormat.jm().format(dateData)}';
    } else {
      dateText = '${DateFormat.yMd().add_jm().format(dateData)}';
    }
    String userName = '';
    if (item.actionType == 'DEBIT')
      userName = item.senderName +
          (item.senderNumber != null ? '(${item.senderNumber})' : '');
    else
      userName = item.receiverName +
          (item.receiverNumber != null ? '(${item.receiverNumber})' : '');
    return Container(
      // padding: EdgeInsets.symmetric(vertical: 13),
      padding: EdgeInsets.only(
          left: AppLeftPadding, right: AppRightPadding, top: 13, bottom: 13),
      decoration:
          BoxDecoration(border: Border(top: BorderSide(color: RadiusColor))),

      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
                color: item.actionType == 'DEBIT' ? Green100 : GridColor4,
                borderRadius: BorderRadius.circular(100)),
            child: Center(
              child: SvgPicture.asset(
                item.actionType == 'DEBIT'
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.transactionType,
                style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
              ),
              Text(
                userName,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    color: SubTextColor),
              ),
              Text(
                'Txn No: ' + item.txCode,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    color: SubTextColor),
              ),
            ],
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '৳${item.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    color:
                        item.actionType == 'DEBIT' ? PrimaryColor : ErrorColor,
                  ),
                ),
                Text(
                  '${dateText}',
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                      color: SubTextColor),
                  textAlign: TextAlign.end,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: GetBuilder<StatementController>(initState: (_) async {
      StatementController controller = Get.find<StatementController>();
      isLoading = true;
      Response response = await controller.getStatement();
      if (response.statusCode == 200) {
        statements = List<StatementModel>.from(response.body['statement']
            .map(((item) => new StatementModel.fromJson(item))));
      }
      isLoading = false;
      controller.update();
    }, builder: (controller) {
      return Scaffold(
        appBar: CommonAppBar(
          text: 'statement'.tr,
          showAction: false,
          showLeading: false,
        ),
        // body: StatementTabBarFeatures(),
        body: isLoading
            ? Container(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            : SingleChildScrollView(
                child: Padding(
                    padding: EdgeInsets.only(top: 30),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...statements.map((item) => ListTile(item))
                        ]))),
      );
    }));
  }
}
