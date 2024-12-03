import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:flutter/material.dart';

const double AppLeftPadding = 20.0;
const double AppRightPadding = 20.0;
const double AppTopPadding = 30.0;
const double UtilityBillTopPadding = 10.0;
const double HomeLeftPadding = 23.0;
const double HomeRightPadding = 23.0;
const Color TextFieldFillColor = Colors.white;
const Color TextFieldBorderColor = Color(0xFFC2C2C2);
const double BtnBorderRadious = 10.0;
const double TextFieldHeight = 0.08;
const double BtnFontSize = 20.0;
const double BtnHeight = 0.08;
const double FooterTextPadding = 0.03;
const double AppBottomPadding = 0.05;
const double FooterButtonPadding = 48;

const TextStyle TextFieldTextStyle = TextStyle(
    color: Colors.black,
    fontSize: Dimensions.FONT_SIZE_DEFAULT,
    fontWeight: FontWeight.w400);
const TextStyle TextFieldPlaceholderStyle = TextStyle(
    color: Color(0xFF909090),
    fontSize: Dimensions.FONT_SIZE_DEFAULT,
    fontWeight: FontWeight.w400);
const double TextfieldHorizontalPadding = 10;
const double TextfieldVerticalPadding = 17;
const double DropdownVerticalPadding = 13;
const double TextFieldBorderRadious = 10.0;

const double SvgIconHeight = 18;
const double SvgIconWidth = 18;

OutlineInputBorder TextFieldInputBorder({Color color = TextFieldBorderColor}) {
  return OutlineInputBorder(
    borderSide: BorderSide(color: color),
    borderRadius: BorderRadius.circular(TextFieldBorderRadious),
  );
}

TextStyle RichTextNormaStyle = TextStyle(
  fontSize: 14,
  color: Colors.black,
  fontWeight: FontWeight.w400,
  height: 1.5,
);

TextStyle RichTextBoldStyle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.bold,
  color: Colors.black,
  height: 1.5,
);

Widget SpaceVerticalVerySmall() => SizedBox(height: 5);
Widget SpaceVerticalSmall() => SizedBox(height: 10);
Widget SpaceVerticalMedium() => SizedBox(height: 16);
Widget SpaceVerticalLarge() => SizedBox(height: 25);
Widget SpaceVerticalExtraLarge() => SizedBox(height: 32);

Widget SpaceHorizontalSmall() => SizedBox(width: 10);
Widget SpaceHorizontalMedium() => SizedBox(width: 16);
Widget SpaceHorizontalLarge() => SizedBox(width: 25);

Widget SpaceCustom(double height, double width) => SizedBox(
      height: height,
      width: width,
    );

const BorderRadius BorderRadiusMedium = BorderRadius.all(Radius.circular(10));
const BorderRadius BorderRadiusSmall = BorderRadius.all(Radius.circular(8));
const BorderRadius BorderRadiusExtraSmall =
    BorderRadius.all(Radius.circular(4));

Widget IconCircular(
        {required String iconPath, double height = 50, double width = 50}) =>
    Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        image:
            DecorationImage(image: AssetImage(iconPath), fit: BoxFit.scaleDown),
      ),
    );
const BoxShadow ShadowMedium = BoxShadow(
  color: const Color(0x29000000),
  offset: Offset(0, 3),
  blurRadius: 5,
);

Widget inputShadowBox({color, child}) => Container(
      child: child,
      height: 50,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TextFieldBorderRadious),
          bottom: Radius.circular(TextFieldBorderRadious),
        ),
        boxShadow: [
          BoxShadow(
            color: TextFieldBorderColor.withOpacity(.5),
            blurRadius: 3,
            offset: const Offset(0, 0),
          ),
        ],
      ),
    );

/// * Use this enum on Snackbar / Toasts / Notification /Message Box
enum SnackbarType { Success, Information, Warning, Failed }

/// Widget to render blank grid card
Widget blackGridCard() {
  return Container(
    width: (SizeConfig.screenWidth! - 60) / 3,
    height: (SizeConfig.screenWidth! - 60) / 3.6,
  );
}

/// Widget to render horizontal line
Widget horizontalLine() => Container(
      height: .2,
      color: SubTextColor,
    );
