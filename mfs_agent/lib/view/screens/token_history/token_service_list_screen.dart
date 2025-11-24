import 'package:agentapp/controller/token_history_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/tokens/token_service/token_item_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/header_underlined.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TokenServiceListScreen extends StatefulWidget {
  const TokenServiceListScreen({super.key});

  @override
  State<TokenServiceListScreen> createState() => TokenServiceListScreenState();
}

class TokenServiceListScreenState extends State<TokenServiceListScreen> {
  final TokenHistoryController _controller = Get.find<TokenHistoryController>();

  @override
  void initState() {
    super.initState();
    _controller.fetchTokenServiceList();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: GetBuilder<TokenHistoryController>(
        builder: (controller) => Scaffold(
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
                HeaderUnderlined(
                    title: "all_organizations".tr, textColor: COLOR_INPUT_TEXT),
                SpaceVerticalVerySmall(),
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (controller.tokenItemList.isEmpty) {
                      return Center(
                        child: Text("data_not_found".tr),
                      );
                    }

                    return ListView.builder(
                        shrinkWrap: true,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: BouncingScrollPhysics(),
                        itemCount: controller.tokenItemList.length,
                        itemBuilder: (context, index) {
                          TokenItemModel tokenItem =
                              controller.tokenItemList[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 5),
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
                              onTap: () =>
                                  controller.onServiceScreenNextTap(tokenItem),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                              style: ListTileStyle.list,
                              visualDensity: VisualDensity.compact,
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
