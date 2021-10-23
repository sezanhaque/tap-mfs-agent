import 'package:mfs_agent/models/mobile_operator.dart';
import 'package:mfs_agent/util/image_constants.dart';

List<MobileOperator> operators = [
  new MobileOperator(
    key: '1',
    imagePath: ImageConstants.logo_grameen,
    isSelected: false,
    name: "GrameenPhone",
  ),
  new MobileOperator(
    key: '2',
    imagePath: ImageConstants.logo_robi,
    isSelected: false,
    name: "Robi",
  ),
  /*new MobileOperator(
    key: '3',
    imagePath: ImageConstants.logo_airtel,
    isSelected: false,
    name: "Airtel",
  ),*/
  new MobileOperator(
    key: '4',
    imagePath: ImageConstants.logo_banglalink,
    isSelected: false,
    name: "BanglaLink",
  ),
  new MobileOperator(
    key: '5',
    imagePath: ImageConstants.logo_teletalk,
    isSelected: false,
    name: "Teletalk",
  ),
];
