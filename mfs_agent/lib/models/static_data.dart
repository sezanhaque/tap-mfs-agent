import 'package:mfs_agent/models/mobile_operator.dart';
import 'package:mfs_agent/util/images.dart';

List<MobileOperator> operators = [
  new MobileOperator(
    key: '1',
    imagePath: Images.logo_grameen,
    isSelected: false,
    name: "GrameenPhone",
  ),
  new MobileOperator(
    key: '2',
    imagePath: Images.logo_robi,
    isSelected: false,
    name: "Robi",
  ),
  new MobileOperator(
    key: '3',
    imagePath: Images.logo_airtel,
    isSelected: false,
    name: "Airtel",
  ),
  new MobileOperator(
    key: '4',
    imagePath: Images.logo_banglalink,
    isSelected: false,
    name: "BanglaLink",
  ),
  new MobileOperator(
    key: '5',
    imagePath: Images.logo_teletalk,
    isSelected: false,
    name: "Teletalk",
  ),
];
