import 'package:agentapp/data/model/response/order_model.dart';
import 'package:agentapp/helper/date_converter.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderWidget extends StatelessWidget {
  final OrderModel orderModel;
  const OrderWidget({super.key, required this.orderModel});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      //onTap: () => Get.toNamed(RouteHelper.getOrderDetailsRoute(orderModel.id), arguments: ),
      child: Container(
        padding: EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
        margin: EdgeInsets.only(bottom: Dimensions.PADDING_SIZE_SMALL),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Theme.of(context).cardColor,
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${'order_id'.tr}: #${orderModel.id}',
                  style: robotoMedium,
                ),
                Text(
                  '${2} ${2 < 2 ? 'item'.tr : 'items'.tr}',
                  style: robotoRegular,
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateConverter.isoStringToLocalDateAndTime(
                    orderModel.createdAt!,
                  ),
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                    color: Theme.of(context).disabledColor,
                  ),
                ),
                Icon(
                  Icons.arrow_forward,
                  color: Theme.of(context).primaryColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
