import 'package:agentapp/controller/token_history_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/tokens/token_item_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TokenHistoryListScreen extends StatefulWidget {
  TokenHistoryListScreen({Key? key}) : super(key: key);

  @override
  State<TokenHistoryListScreen> createState() => _TokenHistoryListScreenState();
}

class _TokenHistoryListScreenState extends State<TokenHistoryListScreen> {
  final TokenHistoryController _controller = Get.find<TokenHistoryController>();

  @override
  void initState() {
    super.initState();
    _controller.fetchTokens();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: GetBuilder<TokenHistoryController>(
        builder: (_controller) => Scaffold(
          appBar: CustomAppBar(title: "token_history".tr),
          body: Padding(
            padding: EdgeInsets.only(
              left: AppLeftPadding,
              right: AppLeftPadding,
              top: UtilityBillTopPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  alignment: Alignment(-1, 0),
                  child: Text(
                    'all_organizations'.tr,
                    textAlign: TextAlign.start,
                    style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                        color: COLOR_INPUT_TEXT),
                  ),
                ),
                SpaceVerticalSmall(),
                Container(
                  height: .2,
                  color: SubTextColor,
                ),
                SpaceVerticalVerySmall(),
                Expanded(
                  child: Obx(() {
                    if (_controller.isLoading.value)
                      return Center(child: CircularProgressIndicator());

                    if (_controller.tokenItemList.isEmpty)
                      return Center(
                        child: Text("data_not_found".tr),
                      );

                    return ListView.builder(
                        shrinkWrap: true,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: BouncingScrollPhysics(),
                        itemCount: _controller.tokenItemList.length,
                        itemBuilder: (context, index) {
                          TokenItemModel tokenItem =
                              _controller.tokenItemList[index];

                          return Container(
                            child: ListTile(
                              contentPadding: EdgeInsets.all(0.0),
                              title: Text(tokenItem.description ?? "N/A"),
                              subtitle: Text(tokenItem.code ?? "N/A"),
                              trailing: Icon(
                                Icons.arrow_forward,
                                color: Colors.green,
                              ),
                              leading: CachedNetworkImage(
                                width: Dimensions.LOGO_WIDTH,
                                height: Dimensions.LOGO_HEIGHT,
                                imageUrl: tokenItem.iconSource ?? "",
                                fit: BoxFit.contain,
                                placeholder: (context, url) =>
                                    CircularProgressIndicator(),
                                errorWidget: (context, url, error) =>
                                    Image.asset(
                                  ImageConstants.TAP_LOGO,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              onTap: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                _controller.selectedTokenItem = tokenItem;
                                // Get.toNamed(RouteHelper
                                //     .getTrnsUtilityBillDynamicInputScreen());
                              },
                            ),
                          );
                        });
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
