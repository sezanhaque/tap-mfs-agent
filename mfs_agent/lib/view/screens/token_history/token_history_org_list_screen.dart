import 'package:agentapp/controller/token_history_controller.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TokenHistoryOrgListScreen extends StatefulWidget {
  TokenHistoryOrgListScreen({Key? key}) : super(key: key);

  final TokenHistoryController _controller = Get.put(TokenHistoryController());

  @override
  State<TokenHistoryOrgListScreen> createState() =>
      _TokenHistoryOrgListScreenState();
}

class _TokenHistoryOrgListScreenState extends State<TokenHistoryOrgListScreen> {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: GetBuilder<TokenHistoryController>(
        builder: (_controller) => Scaffold(
          appBar: CustomAppBar(title: "token".tr),
          body: Padding(
            padding: EdgeInsets.only(
              left: AppLeftPadding,
              right: AppLeftPadding,
              top: UtilityBillTopPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Obx(() {
                    if (_controller.isLoading.value)
                      return Center(child: CircularProgressIndicator());

                    if (_controller.orgList.isEmpty)
                      return Center(
                        child: Text("no_data_found".tr),
                      );

                    return ListView.builder(
                        shrinkWrap: true,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: BouncingScrollPhysics(),
                        itemCount: _controller.orgList.length,
                        itemBuilder: (context, index) {
                          Map<String, dynamic> _org = _controller.orgList[index];

                          return Container(
                            child: ListTile(
                              contentPadding: EdgeInsets.all(0.0),
                              title: Text(_org),
                              subtitle: Text(_org),
                              trailing: Icon(
                                Icons.arrow_forward,
                                color: Colors.green,
                              ),
                              leading: CachedNetworkImage(
                                width: Dimensions.LOGO_WIDTH,
                                height: Dimensions.LOGO_HEIGHT,
                                imageUrl: _org,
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
                                _controller.selectedOrg = _org;
                                Get.toNamed(RouteHelper
                                    .getTrnsUtilityBillDynamicInputScreen());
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
