import 'package:agentapp/models/mobile_operator.dart';
import 'package:agentapp/util/image_constants.dart';

List<MobileOperator> operators = [
  MobileOperator(
    key: '1',
    imagePath: ImageConstants.logo_grameen,
    isSelected: false,
    name: "GrameenPhone",
  ),
  MobileOperator(
    key: '2',
    imagePath: ImageConstants.logo_robi,
    isSelected: false,
    name: "Robi",
  ),
  MobileOperator(
    key: '3',
    imagePath: ImageConstants.CIRKLE_LOGO,
    isSelected: false,
    name: "Cirkle (Airtel)",
  ),
  MobileOperator(
    key: '4',
    imagePath: ImageConstants.logo_banglalink,
    isSelected: false,
    name: "Banglalink",
  ),
  MobileOperator(
    key: '5',
    imagePath: ImageConstants.logo_teletalk,
    isSelected: false,
    name: "Teletalk",
  ),
];
