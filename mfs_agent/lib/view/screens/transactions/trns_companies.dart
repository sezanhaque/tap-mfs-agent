import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/companyModel.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/header_underlined.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({Key key}) : super(key: key);

//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

class TrnsCompaniesScreen extends StatelessWidget {
  //bool showBalance = false;
  companyOnTap(CompanyModel company, TrnsController controller) {
    controller.resetCompanyValues();
    controller.selectedCompany = company;
    if (int.parse(Get.parameters['trnsType']) == TrnsType.Institution.index) {
      controller.nextPageFromCompanies();
    } else if (int.parse(Get.parameters['trnsType']) ==
        TrnsType.Insurance.index) {
      // Manually adding Wada Insurance
      if (company.code == "WI") {
        Get.toNamed(RouteHelper.getWaadaaInsureScreen(
            int.parse(Get.parameters['trnsType'])));
      } else {
        Get.toNamed(RouteHelper.getTrnsInfoInputScreen(
            int.parse(Get.parameters['trnsType'])));
      }
      // showTermsAndConditionDialog(controller);
    } else if (int.parse(Get.parameters['trnsType']) ==
        TrnsType.Utilities.index) {
      controller.nextPageFromCompanies();
    }
  }

  Widget ButtonSecondary() {
    return Container(
      height: 26,
      width: 85,
      decoration: BoxDecoration(
          border: Border.all(width: 1, color: PrimaryColor),
          borderRadius: BorderRadius.all(Radius.circular(8)),
          color: Colors.white),
      child: Center(
        child: Text(
          "Cancel",
          style: TextStyle(color: PrimaryColor),
        ),
      ),
    );
  }

  Widget ButtonPrimary() {
    return Container(
      height: 26,
      width: 85,
      decoration:
          BoxDecoration(borderRadius: BorderRadiusSmall, color: PrimaryColor),
      child: Center(
        child: Text(
          "OK",
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  showTermsAndConditionDialog(TrnsController controller) {
    Get.dialog(
        AppDialog(
          onClose: () => Get.back(),
          child: Center(
            child: (Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "terms_and_conditions".tr,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SpaceVerticalMedium(),
                RichText(
                  text: new TextSpan(
                    text: 'By proceeding, you agree to the ',
                    style: new TextStyle(
                      fontSize: 14.0,
                      color: Colors.black,
                    ),
                    children: <TextSpan>[
                      TextSpan(
                        text: 'Terms & Conditions.',
                        style: new TextStyle(color: PrimaryColor),
                        recognizer: new TapGestureRecognizer()
                          ..onTap = () {
                            Get.back();

                            Get.toNamed(RouteHelper.getTrnsCompanyTermsScreen(
                                int.parse(Get.parameters['trnsType'])));
                          },
                      ),
                    ],
                  ),
                ),
                SpaceVerticalMedium(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                        onTap: () => Get.back(), child: ButtonSecondary()),
                    SpaceHorizontalSmall(),
                    GestureDetector(
                        onTap: () {
                          Get.back();
                          Get.toNamed(RouteHelper.getTrnsInfoInputScreen(
                              int.parse(Get.parameters['trnsType'])));
                        },
                        child: ButtonPrimary())
                  ],
                ),
                SpaceVerticalMedium(),
              ],
            )),
          ),
        ),
        barrierDismissible: false);
  }

  /// This is the function that builds the search bar widget
  Widget searchBar(TrnsController controller) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'search_institution_name'.tr,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w300),
          ),
          SizedBox(
            height: 15,
          ),
          FormBuilder(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ShadowedTextField(
              ctrl: controller.searchTextController,
              keyboardType: TextInputType.text,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^[a-zA-Z ]+$')),
              ],
              autofocus: false,
              hintText: getPlaceholderText().tr,
              onChange: (text) {
                Get.find<TrnsController>().onSearchTextChanged(text);
              },
            ),
          ),
          SizedBox(
            height: 15,
          ),
        ],
      ),
    );
  }

  /// Get the placeholder text for the search bar
  String getPlaceholderText() {
    int trnsType = int.parse(Get.parameters['trnsType']);
    if (trnsType == TrnsType.Institution.index) {
      return "institution_name_hint".tr;
    } else if (trnsType == TrnsType.Insurance.index) {
      return "insurance_name_hint".tr;
    } else if (trnsType == TrnsType.Utilities.index) {
      return "all_organizations".tr;
    }
  }

  String getHeaderText() {
    int trnsType = int.parse(Get.parameters['trnsType']);
    if (Get.find<TrnsController>().searchTextController.text.isNotEmpty) {
      return "searched_result".tr;
    }
    if (trnsType == TrnsType.Institution.index) {
      return "all_institutions".tr;
    } else if (trnsType == TrnsType.Insurance.index) {
      return "all_companies".tr;
    } else if (trnsType == TrnsType.Utilities.index) {
      return "all_organizations".tr;
    }
  }

  ListView getStaticListView(TrnsController controller) {
    return ListView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: controller.getChunks(controller.foundCompanies).length,
        itemBuilder: (BuildContext context, int index) {
          var companyChunks = controller.getChunks(controller.foundCompanies);
          return Column(
            children: [
              Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List<Widget>.from(
                      companyChunks[index].map((CompanyModel company) {
                    return company == null
                        ? Container(
                            width: (SizeConfig.screenWidth - 60) / 3,
                            height: (SizeConfig.screenWidth - 60) / 3.6,
                          )
                        : GestureDetector(
                            onTap: () {
                              companyOnTap(company, controller);
                            },
                            child: GridCardUnit(
                              cardWidth: (SizeConfig.screenWidth - 60) / 3,
                              cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                              color: GridColor5,
                              cardBodyImgPath:
                                  // ImageConstants.scan_qr,
                                  company.iconSource,
                              cardFooterText: company.description,
                            ),
                          );
                  }).toList())),
              SpaceVerticalMedium()
            ],
          );
        });
  }

  int getTrnsTypeTitle() {
    if (Get.parameters.containsKey('trnsType')) {
      return int.parse(Get.parameters['trnsType']);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<TrnsController>(
        initState: (_) async {
          TrnsController controller = Get.find<TrnsController>();

          controller.resetValues();

          /// Setting static Adamjee College
          if (int.parse(Get.parameters['trnsType']) ==
              TrnsType.Institution.index) {
            controller.getDemoInstitution();
          } else {
            controller.isLoading = true;
            await controller
                .fetchCompanies(int.parse(Get.parameters['trnsType']));
          }

          controller.searchTextController.text = "";
        },
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(
              title: getTrnsAppBarTitle(transactionType: getTrnsTypeTitle()),
            ),
            //bottomNavigationBar: BottomNavBar(),
            body: controller.isLoading
                ? Container(child: Center(child: CircularProgressIndicator()))
                : Container(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.only(
                            left: AppLeftPadding,
                            right: AppRightPadding,
                            top: 30),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // searchBar(controller),
                            int.parse(Get.parameters['trnsType']) ==
                                    TrnsType.Institution.index
                                ? searchBar(controller)
                                : Container(),
                            HeaderUnderlined(
                                title: getHeaderText(),
                                textColor: COLOR_INPUT_TEXT),
                            SpaceVerticalMedium(),
                            ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: controller
                                    .getChunks(controller.foundCompanies)
                                    .length,
                                itemBuilder: (BuildContext context, int index) {
                                  var companyChunks = controller
                                      .getChunks(controller.foundCompanies);
                                  return Column(
                                    children: [
                                      Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: List<Widget>.from(
                                              companyChunks[index]
                                                  .map((CompanyModel company) {
                                            return company == null
                                                ? Container(
                                                    width: (SizeConfig
                                                                .screenWidth -
                                                            60) /
                                                        3,
                                                    height: (SizeConfig
                                                                .screenWidth -
                                                            60) /
                                                        3.6,
                                                  )
                                                : GestureDetector(
                                                    onTap: () {
                                                      companyOnTap(
                                                          company, controller);
                                                    },
                                                    child: GridCardUnit(
                                                      cardWidth: (SizeConfig
                                                                  .screenWidth -
                                                              60) /
                                                          3,
                                                      cardHeight: (SizeConfig
                                                                  .screenWidth -
                                                              60) /
                                                          3.6,
                                                      color: GridColor5,
                                                      cardBodyImgPath:
                                                          // ImageConstants.scan_qr,
                                                          company.iconSource,
                                                      cardFooterText:
                                                          company.description,
                                                    ),
                                                  );
                                          }).toList())),
                                      SpaceVerticalMedium()
                                    ],
                                  );
                                }),
                            SpaceVerticalMedium(),
                            // HeaderUnderlined(
                            //     title: "institution_bill".tr,
                            //     textColor: COLOR_INPUT_TEXT),
                            // SpaceVerticalMedium(),
                            // SingleChildScrollView(
                            //   scrollDirection: Axis.horizontal,
                            //   child: Row(
                            //       children: List.generate(10, (index) {
                            //     return Padding(
                            //       padding: const EdgeInsets.only(right: 10),
                            //       child: BillInfoCard(
                            //         width: (SizeConfig.screenWidth) / 3,
                            //         date: "24 feb 2021",
                            //         color: Colors.blue,
                            //         headerIconPath: ImageConstants.fundtransfer,
                            //         title: "Cool",
                            //         subTitle: "Very Nice",
                            //         amount: 9000.00,
                            //         description: Column(
                            //           crossAxisAlignment:
                            //               CrossAxisAlignment.start,
                            //           children: [
                            //             Text(
                            //               "Power Lever: 9000",
                            //               style: TextStyle(
                            //                   fontSize: Dimensions
                            //                       .FONT_SIZE_EXTRA_SMALL),
                            //             ),
                            //             Text("Race: Sayan")
                            //           ],
                            //         ),
                            //       ),
                            //     );
                            //   })),
                            // )
                          ],
                        ),
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class BillInfoCard extends StatelessWidget {
  final Color color;
  final String headerIconPath;
  final String date;
  final String title;
  final String subTitle;
  final double amount;
  final Widget description;
  final double width;

  const BillInfoCard(
      {Key key,
      this.color,
      this.headerIconPath,
      this.date,
      this.title,
      this.subTitle,
      this.amount,
      this.description,
      this.width})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Container(
      width: width,
      padding: EdgeInsets.all(10),
      // width: cardWidth ?? (SizeConfig.screenWidth - 90) / 2,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadiusMedium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconCircular(
                height: 25,
                width: 25,
                iconPath: headerIconPath,
              ),
              Container(
                  padding: EdgeInsets.symmetric(vertical: 3, horizontal: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadiusMedium,
                  ),
                  child: Text(date,
                      style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL)))
            ],
          ),
          SpaceVerticalSmall(),
          Text(
            title,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
          ),
          Text(subTitle ?? "",
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT)),
          Container(
              padding: EdgeInsets.symmetric(vertical: 15), child: description),
          Container(
              width: double.maxFinite,
              padding: EdgeInsets.symmetric(vertical: 3, horizontal: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadiusMedium,
              ),
              child: Center(
                child: Text(amount.toString(),
                    style:
                        TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE)),
              ))
        ],
      ),
    );
  }
}
