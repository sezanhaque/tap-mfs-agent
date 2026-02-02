
// ignore_for_file: constant_identifier_names, camel_case_types

List<String> ImplementedBills = [
  'NID',
  // 'INSURANCE',
  'INSTITUTIONS',
  // 'ELECTRICITY',
  // "বিদ্যুৎ",
  // 'DPDC',
  // 'DPDCPR',
  // 'DESCO',
  // 'DESPR',
  // 'REBPR',
  // 'REBPO',
  'B2BREFUND',
  // "NESCO",
  // "NESPR",
  // "WATER",
  // "পানি",
  // "WASADE",
  // "WASAKE",
  // "GAS",
  // "গ্যাস",
  // "BAKHRE",
  // "WZPDCE",
  // "JALGE",
  // "PASGE",
  // "LNTXE",
  // "BPDBPR",
  // "KGDCL",
  "ARMY_RECRUITMENT"
];

List<String> implementedPDFStatement = [
  "DPDC Postpaid",
  "DPDC Prepaid",
  "BPDB Prepaid",
  "BPDBPR",
  "Palli Bidyut Prepaid",
  "Palli Bidyut Postpaid"
];

enum statementPDFType { BPDBPR, REBPR, REBPO, DPDCPR, DPDCPO }

// List<Map<String, String>> receipt = [
//   {enumToString(value: statementPDFType.DPDCPO): "DPDC Postpaid"},
// ];
