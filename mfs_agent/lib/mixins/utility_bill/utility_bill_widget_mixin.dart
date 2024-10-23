import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/view/commonComponents/header_underlined.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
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
mixin UtilityBillWidgetMixin {
  /// Widget for Search Bar
  Widget searchBar(UtilityBillController _controller) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeaderUnderlined(
              title: UtilityBillService.getSearchBarHeaderName(
                  type: int.parse(Get.parameters['type']!)),
              textColor: COLOR_INPUT_TEXT),
          SpaceVerticalMedium(),
          FormBuilder(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ShadowedTextField(
              ctrl: _controller.searchTextController,
              keyboardType: TextInputType.text,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^[a-zA-Z ]+$')),
              ],
              autofocus: false,
              hintText: UtilityBillService.getSearchBarHintText(
                  type: int.parse(Get.parameters['type']!)),
              onChange: (text) {
                _controller.fetchUtilityListWithPayload();
              },
            ),
          ),
          SpaceVerticalMedium(),
        ],
      ),
    );
  }
}
