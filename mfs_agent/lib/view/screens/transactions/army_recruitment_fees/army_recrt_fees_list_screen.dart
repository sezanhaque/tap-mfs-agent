import 'package:agentapp/controller/army_recrt_fees_controller.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

import '../../../../helper/ui_utils.dart';
import '../../../../util/dimensions.dart';
import '../../../../util/image_constants.dart';
import '../../../commonComponents/custom_app_bar.dart';
import '../../../commonComponents/search_bar_widget.dart';

class ArmyRecrtFeesListScreen extends StatefulWidget {
  const ArmyRecrtFeesListScreen({Key? key}) : super(key: key);

  @override
  _ArmyRecrtFeesListScreenState createState() =>
      _ArmyRecrtFeesListScreenState();
}

class _ArmyRecrtFeesListScreenState extends State<ArmyRecrtFeesListScreen> {
  final ArmyRecrtFeesController _controller = ArmyRecrtFeesController.to;

  @override
  void initState() {
    super.initState();
    // _controller.fetchArmyRecrtFeesList();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
        child: Scaffold(
      appBar: CustomAppBar(
        title: 'recruitment'.tr,
      ),
      body: Padding(
        padding: EdgeInsets.only(
            left: AppLeftPadding,
            right: AppRightPadding,
            top: UtilityBillTopPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SearchBarWidget(
              headerText: "recruitment".tr,
              textEditingController: _controller.searchController,
              hintText: "search_institution_name".tr,
              onChange: (text) {
                _controller.filterList();
              },
            ),
            Expanded(
              child: Obx(
                () {
                  if (_controller.isLoading.value)
                    return Center(child: CircularProgressIndicator());
                  else if (_controller.armyRecrtFeesList.isEmpty)
                    return Center(
                        child: Text("data_not_found".tr.toUpperCase()));

                  return CustomScrollView(
                    slivers: [
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return Container(
                              child: ListTile(
                                contentPadding: EdgeInsets.all(0.0),
                                title: Text(_controller.armyRecrtFeesList[index]
                                        .circularName ??
                                    ''),
                                // subtitle: Text(_utilityCompany.billerCode),
                                trailing: Icon(
                                  Icons.arrow_forward,
                                  color: Colors.green,
                                ),
                                leading: CachedNetworkImage(
                                  width: Dimensions.LOGO_WIDTH,
                                  height: Dimensions.LOGO_HEIGHT,
                                  imageUrl: _controller
                                          .armyRecrtFeesList[index].logo ??
                                      '',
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
                                },
                              ),
                            );
                          },
                          childCount: _controller.armyRecrtFeesList.length,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ));
  }
}
