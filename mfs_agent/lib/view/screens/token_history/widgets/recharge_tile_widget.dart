import 'package:agentapp/controller/token_history_controller.dart';
import 'package:agentapp/models/tokens/token_model/token_recharge_model.dart';
import 'package:agentapp/util/date_time_util.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class RechargeTileWidget extends StatelessWidget {
  const RechargeTileWidget({
    required TokenHistoryController controller,
    required this.tokenRechargeModel,
  }) : _controller = controller;

  final TokenHistoryController _controller;
  final TokenRechargeModel tokenRechargeModel;

  @override
  Widget build(BuildContext context) {
    final _subTitleText = "sequence".tr +
        ": " +
        tokenRechargeModel.sequence! +
        " | " +
        "amount".tr +
        ": " +
        tokenRechargeModel.vendingAmount! +
        " " +
        "bdt".tr;
        
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: Colors.grey.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: ListTile(
        leading: CachedNetworkImage(
          imageUrl: _controller.selectedTokenItem.iconSource!,
          height: Dimensions.LOGO_HEIGHT,
          width: Dimensions.LOGO_WIDTH,
          fit: BoxFit.contain,
          placeholder: (context, url) => CircularProgressIndicator(),
          errorWidget: (context, url, error) =>
              Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
        ),
        title: Text(
          tokenRechargeModel.token ?? "",
          style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _subTitleText,
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL,
                color: Colors.grey[500],
              ),
            ),
            Text(
              DateTimeUtil.formatDateToString(
                  date: tokenRechargeModel.requestTime!,
                  format: DateTimeUtil.DATE_TIME_FORMAT_3),
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_SMALL,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
        trailing: Icon(
          Icons.copy,
          color: Colors.grey[500],
          size: Dimensions.FONT_SIZE_EXTRA_LARGE,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
        style: ListTileStyle.list,
        contentPadding: EdgeInsets.all(10),
        visualDensity: VisualDensity.compact,
        tileColor: Colors.grey[100],
      ),
    );
  }
}
