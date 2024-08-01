import 'package:agentapp/helper/app_utlis.dart';

List<String> ImplementedBills = [
  'NID',
  'INSURANCE',
  'INSTITUTIONS',
  'ELECTRICITY',
  'DPDC',
  'DPDCPR',
  'DESCO',
  'DESPR',
  'REBPR',
  'REBPO',
  'B2BREFUND',
  "বিদ্যুৎ",
  "NESCO",
  "NESPR",
  "WATER",
  "পানি",
  "WASADE",
  "WASAKE",
  "GAS",
  "গ্যাস",
  "BAKHRE",
  "WZPDCE",
  "JALGE",
  "PASGE",
  "LNTXE",
  "BPDBPR"
];

List<String> implementedPDFStatement = [
  "DPDC Postpaid",
  "DPDC Prepaid",
  "BPDB Prepaid",
  "BPDBPR",
  "Palli Bidyut Prepaid",
  "Palli Bidyut Postpaid",
  "Bill Pay",
];

enum statementPDFType { BPDBPR, REBPR, REBPO, DPDCPR, DPDCPO }

// List<Map<String, String>> receipt = [
//   {enumToString(value: statementPDFType.DPDCPO): "DPDC Postpaid"},
// ];
