import 'package:agentapp/controller/token_history_controller.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/tokens/token_model/token_recharge_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/interactive_tile_button.dart';
import 'package:agentapp/view/screens/token_history/widgets/recharge_tile_widget.dart';
import 'package:agentapp/view/screens/token_history/widgets/token_header_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class TokenListScreen extends StatefulWidget {
  const TokenListScreen({Key? key}) : super(key: key);

  @override
  _TokenListScreenState createState() => _TokenListScreenState();
}

class _TokenListScreenState extends State<TokenListScreen> {
  final TokenHistoryController _controller = Get.find<TokenHistoryController>();

  void onTileTap(String token) {
    Clipboard.setData(
      ClipboardData(
        text: token,
      ),
    );
    if (!Get.isSnackbarOpen) {
      showSnackBar(
        message: 'token_copied'.tr,
        type: SnackbarType.Information.index,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: Scaffold(
        appBar: CustomAppBar(title: "token_history".tr),
        body: Padding(
          padding: EdgeInsets.only(
            left: AppLeftPadding,
            right: AppLeftPadding,
            top: AppTopPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TokenHeaderWidget(controller: _controller),
              SpaceVerticalMedium(),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(
                  "last_four_tokens".tr,
                  style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  ),
                ),
              ),
              SpaceVerticalSmall(),
              horizontalLine(),
              SpaceVerticalMedium(),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _controller.tokenRechargeList.length,
                  itemBuilder: (context, index) {
                    if (_controller.tokenRechargeList.isEmpty) {
                      return Center(child: Text("data_not_found".tr));
                    }

                    TokenRechargeModel tokenRechargeModel =
                        _controller.tokenRechargeList[index];

                    return InteractiveTileButton(
                      onTap: () => onTileTap(
                        tokenRechargeModel.token ?? "",
                      ),
                      child: RechargeTileWidget(
                          controller: _controller,
                          tokenRechargeModel: tokenRechargeModel),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
