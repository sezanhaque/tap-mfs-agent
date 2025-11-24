import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/utility_bill/ub_info_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

/// Mixin for Utility Bill Widgets to inherit from.
///
/// This mixin provides common functionalities for all Utility Bill Widgets.
///
/// It includes:
/// - search bar widget
///
/// @author: Sayedul Haque Sarker
///
/// @email: sezansarker@gmail.com
mixin UbWidgetMixin {
  Widget searchBar(UtilityBillController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          alignment: Alignment(-1, 0),
          child: Text(
            controller.utilityBill.searchBarHeaderName,
            textAlign: TextAlign.start,
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
              color: COLOR_INPUT_TEXT,
            ),
          ),
        ),
        SpaceVerticalVerySmall(),
        FormBuilder(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ShadowedTextField(
            ctrl: controller.searchTextController,
            keyboardType: TextInputType.text,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^[a-zA-Z ]+$')),
            ],
            autofocus: false,
            hintText: controller.utilityBill.searchBarHintText,
            onChange: (text) {
              controller.filterUtilityBillList();
            },
          ),
        ),
        SpaceVerticalSmall(),
        Container(height: .2, color: SubTextColor),
        SpaceVerticalVerySmall(),
      ],
    );
  }
}

/// Mixin for Utility Bill Dynamic Input Screen Widgets to inherit from.
mixin UbDynamicInputWidgetMixin {
  /// This Widget is used to create the title bar of the screen with the biller name and logo.
  ///
  /// It also includes the underline for the title bar.
  Widget titleBarUnderline({required String title, required String logo}) {
    return Column(
      children: [
        Row(
          children: [
            CachedNetworkImage(
              width: Dimensions.LOGO_WIDTH,
              height: Dimensions.LOGO_HEIGHT,
              imageUrl: logo,
              placeholder: (context, url) => CircularProgressIndicator(),
              errorWidget: (context, url, error) =>
                  Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
            ),
            SpaceHorizontalMedium(),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.start,
                style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
              ),
            ),
          ],
        ),
        SpaceVerticalSmall(),
        horizontalLine(),
      ],
    );
  }
}

/// Mixin for Utility Bill Details Widgets to inherit from.
///
/// This mixin provides common functionalities for all Utility Bill Details Widgets.
///
/// It includes:
/// - get header info widget
/// - get utility bill info widget
/// - billing info list widget
mixin UbDetailsWidgetMixin {
  /// Widget for Utility Bill Details Header Info.
  Widget getHeaderInfo({
    required String title,
    required String imageUrl,
    String titleName = "to",
  }) {
    return Row(
      children: [
        Text(
          '${titleName.tr}: ',
          style: TextStyle(
            fontSize: Dimensions.FONT_SIZE_DEFAULT,
            color: SubTextColor,
          ),
        ),
        SpaceHorizontalMedium(),
        Expanded(
          child: Text(title, style: TextStyle(color: SubTextColor)),
        ),
        CachedNetworkImage(
          imageUrl: imageUrl,
          width: 40,
          height: 40,
          fit: BoxFit.contain,
          placeholder: (context, url) => CircularProgressIndicator(),
          errorWidget: (context, url, error) =>
              Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
        ),
      ],
    );
  }

  /// Widget for Utility Bill Details Summary Info.
  ///
  /// It will generate a list of billing info based on the payload of the Utility Bill Summary.
  Widget getUtilityBillInfo(UbInfoModel utilityBillSummary) {
    return Column(
      children: [
        CardWrap(
          cardWidth: double.maxFinite,
          color: COLOR_INPUT_TEXT_BACKGROUND,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: utilityBillSummary.data!.payload
                  .map<Widget>(
                    (UbInfoPayload item) => billingInfoList(
                      label: item.label!,
                      value: item.value ?? "N/A",
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        SpaceVerticalMedium(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: "${'bill_status'.tr}: ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: 'unpaid'.tr,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ErrorColor,
                    ),
                  ),
                ],
              ),
            ),
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: "${'due_amount'.tr}: ",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: "৳ ${utilityBillSummary.data!.billAmount}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ErrorColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Widget to render Billing Info List of a transaction using label, value pair.
  ///
  /// Ex: Account Number : 123456
  ///
  /// Here, Account Number is the label, 123456 is the value.
  Widget billingInfoList({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: Text(
              label,
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
            ),
          ),
          Expanded(
            flex: 1,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ": ",
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                ),
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
