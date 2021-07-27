import 'package:flutter/material.dart';
import 'package:mfs_agent/screens/registration/forget_pin.dart';
import 'package:mfs_agent/screens/registration/info_extract.dart';
import 'package:mfs_agent/screens/registration/nid_info.dart';
import 'package:mfs_agent/screens/registration/nid_info_complete.dart';
import 'package:mfs_agent/screens/registration/operator_selection.dart';
import 'package:mfs_agent/screens/registration/other_information.dart';
import 'package:mfs_agent/screens/registration/otp_input.dart';
import 'package:mfs_agent/screens/registration/registration_complete.dart';
import 'package:mfs_agent/screens/registration/registration_nid.dart';
import 'package:mfs_agent/screens/registration/shop_image.dart';
import 'package:mfs_agent/screens/registration/sign_in.dart';
import 'package:mfs_agent/screens/registration/take_selfie.dart';
import 'package:mfs_agent/screens/registration/technical_error.dart';
import 'package:mfs_agent/screens/registration/terms_conditions.dart';
import 'package:mfs_agent/screens/registration/tin_certificate.dart';
import 'package:mfs_agent/screens/registration/trade_license.dart';
import 'package:mfs_agent/screens/test_view.dart';
import 'package:page_transition/page_transition.dart';

class RouteProvider {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // case '/':
      //   return MaterialPageRoute(builder: (context) => SplashView());

      case '/operator-selection':
        return PageTransition(
            child: OperatorSelection(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/otp-input':
        return PageTransition(
            child: OtpInput(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/terms-conditions':
        return PageTransition(
            child: TermsConditions(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/sign-in':
        return PageTransition(
            child: SignIn(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/forget-pin':
        return PageTransition(
            child: ForgetPin(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/registartion-nid-pin':
        return PageTransition(
            child: RegistrationNid(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/technical-error':
        return PageTransition(
            child: TechnicalError(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/nid-info':
        return PageTransition(
            child: NidInfo(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/take-selfie':
        return PageTransition(
            child: TakeSelfie(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/nid-info-complete':
        return PageTransition(
            child: NidInfoComplete(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/registration-complete':
        return PageTransition(
            child: RegistrationComplete(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/other-information':
        return PageTransition(
            child: OtherInformation(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/trade-license':
        return PageTransition(
            child: TradeLicense(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/tin-certificate':
        return PageTransition(
            child: TinCertificate(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/shop-image':
        return PageTransition(
            child: ShopImage(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);
      case '/info-extract':
        return PageTransition(
            child: InfoExtract(),
            curve: Curves.linear,
            type: PageTransitionType.rightToLeft);

      // case '/edit-profile-tag-section':
      //   Map<String, dynamic> values =
      //       settings.arguments as Map<String, dynamic>;
      //   return PageTransition(
      //       child: EditProfileTagSection(
      //           items: values['items'],
      //           section: values['section'],
      //           header: values["header"]),
      //       curve: Curves.linear,
      //       type: PageTransitionType.rightToLeft);

      // case '/test':
      //   Map<String, dynamic> values =
      //   settings.arguments as Map<String, dynamic>;
      //   return MaterialPageRoute(
      //       settings: RouteSettings(name: settings.name, arguments: values),
      //       builder: (context) => TestView(title: values['title']));
      default:
        return MaterialPageRoute(builder: (context) => TestView());
    }
  }
}
