// ignore_for_file: camel_case_types

import 'package:agentapp/services/utility_bill_service.dart';

/// Receipt Service enum to maintain which receipt services have been implemented.
enum ServiceType {
  School_Payment,

  // __________ Electricity Service: Start __________

  // DESCO Service: Start
  DESCO_PREPAID,
  DESCO_POSTPAID,
  DESCO_POSTPAID_2,

  // DESCO Service: End

  // DPDC Service: Start
  DPDC_POSTPAID,
  DPDC_POSTPAID_2,
  DPDC_POSTPAID_3,
  DPDC_PREPAID,
  DPDC_PREPAID_2,
  DPDC_MISCELLANEOUS,
  DPDC_MISCELLANEOUS_2,

  // DPDC Service: End

  // NESCO Electricity Bill: Start
  NESCO_PREPAID,
  NESCO_PREPAID_2,
  NESCO_POSTPAID,
  NESCO_POSTPAID_2,

  // NESCO Electricity Bill: End

  // REB Electricity Bill: Start
  REB_PREPAID,
  REB_PREPAID_2,
  REB_POSTPAID,
  REB_POSTPAID_2,
  REB_POSTPAID_3,
  REB_POSTPAID_4,
  REB_APPLICATION_FEES,
  REB_JAMANAT,

  // REB Electricity Bill: End

  // __________ BPDB Bill: Start __________
  BPDB_PREPAID,
  BPDB_PREPAID_2,
  // __________ BPDB Bill: End __________

  // __________ Electricity Service: End __________

  // __________ EkPay Service: Start __________
  DHAKA_WASA,
  DHAKA_WASA_2,
  KHULNA_WASA,
  KHULNA_WASA_2,
  RAJSHAHI_WASA,
  WEST_ZONE_POSTPAID,
  WEST_ZONE_POSTPAID_2,
  LNTXE,

  // Gas Service: Start
  JALGE,
  PASGE,
  BAKHRE,
  KGDCL,
  TITAS_GAS_NON_METER,
  TITAS_GAS_NON_METER_2,

  // Gas Service: End
  EPORCHA,
  EMUT,
  NSDA,

  // __________ EkPay Service: End __________

  // GOVT Fees: Start
  DNCC_TRADE_LICENSE,
  DNCC_TRADE_LICENSE_2,
  DNCC_HOLDING_TAX,
  DNCC_HOLDING_TAX_2,
  LAND_TAX,
  // GOVT Fees: End

  // Army Recruitment Fees: Start
  MODC,

  // Army Recruitment Fees: End

  // Insurance : Start
  Astha_Life_Insurance,
  Charter_Life_Insurance,
  Guardian_Life_Insurance_Limited,
  MetLife_Alico,
  Prime_Islami_Life_Insurance,
  Rupali_Life_Insurance,
  // Insurance : End

  // Internet Service: Start
  Trust_Innovation_Limited,
  Carnival_Internet,
  AMBER_IT_Internet,
  LINK3,

  // Internet Service: End
  UNIVERSAL_PENSION_AUTHORITY_SHORTCODE,

  UNKNOWN,
}

/// Enum for Receipt Option
enum RECEIPT_DOWNLOAD_OPTION { DOWNLOAD, SHARE }

extension ParseToString on ServiceType {
  /// Extension method for Field Types to get the name of the enum value.
  String toShortString() {
    return toString().split('.').last;
  }
}

/// Receipt Service class to maintain which receipt services have been implemented.
class ReceiptService {
  /// Map of services with enum as the key and String service code as the value.
  ///
  /// This map is used to map the service code to the enum key.
  ///
  /// The service code is used to identify the service in the receipt.
  static final Map<ServiceType, String> _services = {
    ServiceType.School_Payment: "School Payment",

    // __________ Electricity Service: Start __________

    // DESCO Service: Start
    ServiceType.DESCO_PREPAID: "DESPR",
    ServiceType.DESCO_POSTPAID: "DESCO",
    ServiceType.DESCO_POSTPAID_2: "DESCOPO",

    // DESCO Service: End

    // DPDC Service: Start
    ServiceType.DPDC_POSTPAID: "DPDC",
    ServiceType.DPDC_POSTPAID_2: "DPDCPO",
    ServiceType.DPDC_POSTPAID_3: "DPDC Postpaid",
    ServiceType.DPDC_PREPAID: "DPDCPR",
    ServiceType.DPDC_PREPAID_2: "DPDC Prepaid",

    ServiceType.DPDC_MISCELLANEOUS: "DPDCM",
    ServiceType.DPDC_MISCELLANEOUS_2: "DPDC Miscellaneous",

    // DPDC Service: End

    // NESCO Electricity Bill: Start
    ServiceType.NESCO_PREPAID: "NESWS",
    ServiceType.NESCO_PREPAID_2: "NESPR",
    ServiceType.NESCO_POSTPAID: "NESCO",
    ServiceType.NESCO_POSTPAID_2: "NESCOPO",

    // NESCO Electricity Bill: End

    // REB Electricity Bill: Start
    ServiceType.REB_PREPAID: "REBPR",
    ServiceType.REB_PREPAID_2: "Palli Bidyut Prepaid",
    ServiceType.REB_POSTPAID: "REBPO",
    ServiceType.REB_POSTPAID_2: "Palli Bidyut Postpaid",
    ServiceType.REB_POSTPAID_3: "REBPOPayment",
    ServiceType.REB_POSTPAID_4: "Polli Bidyut Postpaid",
    ServiceType.REB_APPLICATION_FEES: "REB01",
    ServiceType.REB_JAMANAT: "REB02",

    // REB Electricity Bill: End

    // __________ BPDB Bill: Start __________
    ServiceType.BPDB_PREPAID: "BPDB Prepaid",
    ServiceType.BPDB_PREPAID_2: "BPDBPR",
    // __________ BPDB Bill: End __________

    // __________ Electricity Service: End __________

    // __________ EkPay Service: Start __________
    ServiceType.DHAKA_WASA: "Dhaka WASA",
    ServiceType.DHAKA_WASA_2: "WASADE",
    ServiceType.KHULNA_WASA: "Khulna WASA",
    ServiceType.KHULNA_WASA_2: "WASAKE",
    ServiceType.RAJSHAHI_WASA: "RWASA",
    ServiceType.WEST_ZONE_POSTPAID: "West Zone Postpaid",
    ServiceType.WEST_ZONE_POSTPAID_2: "WZPDC",
    ServiceType.LNTXE: "LNTXE",

    // Gas Service: Start
    ServiceType.JALGE: "JALGE",
    ServiceType.PASGE: "PASGE",
    ServiceType.BAKHRE: "BAKHRE",
    ServiceType.KGDCL: "KGDCL",
    ServiceType.TITAS_GAS_NON_METER: "TGTNM",
    ServiceType.TITAS_GAS_NON_METER_2: "Titas Gas Non Meter",

    // Gas Service: End
    ServiceType.EPORCHA: "EPORCHA",
    ServiceType.EMUT: "EMUT",
    ServiceType.NSDA: "NSDA",

    // __________ EkPay Service: End __________

    // GOVT Fees: Start
    ServiceType.DNCC_TRADE_LICENSE: "DNCCTradeLicense",
    ServiceType.DNCC_TRADE_LICENSE_2: "DNCCTL",
    ServiceType.DNCC_HOLDING_TAX: "DNCCHoldingTax",
    ServiceType.DNCC_HOLDING_TAX_2: "DNCCHT",
    ServiceType.LAND_TAX: "LNTX",
    // GOVT Fees: End

    // Army Recruitment Fees: Start
    ServiceType.MODC: "MODC",

    // Army Recruitment Fees: End

    // Insurance : Start
    ServiceType.Astha_Life_Insurance: "ALIC",
    ServiceType.Charter_Life_Insurance: "CLI",
    ServiceType.Guardian_Life_Insurance_Limited: "GLIL",
    ServiceType.MetLife_Alico: "MA",
    ServiceType.Prime_Islami_Life_Insurance: "PIL",
    ServiceType.Rupali_Life_Insurance: "RLI",
    // Insurance : End

    // Internet Service: Start
    ServiceType.Trust_Innovation_Limited: "TIL",
    ServiceType.Carnival_Internet: "CARNIVAL",
    ServiceType.AMBER_IT_Internet: "AMBERIT",
    ServiceType.LINK3: "LINK3",

    // Internet Service: End
    ServiceType.UNIVERSAL_PENSION_AUTHORITY_SHORTCODE: "NPA",

    ServiceType.UNKNOWN: "Unknown Service",
  };

  /// Method to get list of services with enum as the key and String service code as the value.
  static List<Map<ServiceType, String>> get servicesList {
    return _services.entries
        .map((e) => {e.key: e.value})
        .toList(growable: false);
  }

  /// Method to check if a service Key is implemented.
  static bool isServiceKeyImplemented(ServiceType service) {
    return _services.containsKey(service);
  }

  /// Method to check if a service Value is implemented.
  ///
  /// It is used in Receipt Screen to check if the service is implemented.
  static bool isServiceValueImplemented(String value) {
    return _services.containsValue(value);
  }

  /// Method to get the service code by enum ServiceType key.
  ///
  /// It is used for static hardcoded values in the code.
  static String? getServiceCode(ServiceType service) {
    return _services[service];
  }

  /// Method to get the ServiceType from the service code.
  ///
  /// It is used to map the service code to the ServiceType enum.
  static ServiceType? getServiceTypeFromValue(String value) {
    final MapEntry<ServiceType, String> match = _services.entries.firstWhere(
      (entry) => entry.value == value,
      orElse: () => const MapEntry(ServiceType.UNKNOWN, ""),
    );
    return match.value == value ? match.key : null;
  }

  // _____ TrnsType to ServiceType mapping: Start _____

  /// Map of UTILITY_BILL_TYPE to corresponding Receipt Services (ServiceType)
  ///
  /// We are mapping the Utility Bill Type to the Receipt Service Type.
  ///
  /// Because we have parent Utility Service and child Receipt Service,
  /// we need to map the Utility Bill Type to the Receipt Service Type.
  static final Map<UTILITY_BILL_TYPE, List<ServiceType>>
  _utilityToReceiptMapping = {
    UTILITY_BILL_TYPE.GAS: [
      ServiceType.JALGE,
      ServiceType.PASGE,
      ServiceType.BAKHRE,
      ServiceType.KGDCL,
    ],
    UTILITY_BILL_TYPE.INSURANCE: [
      // Add corresponding ServiceType for INSURANCE here
    ],
    UTILITY_BILL_TYPE.INTERNET: [
      // Add corresponding ServiceType for INTERNET here
    ],
    UTILITY_BILL_TYPE.GOVT: [
      ServiceType.DNCC_TRADE_LICENSE,
      ServiceType.DNCC_TRADE_LICENSE_2,
      ServiceType.DNCC_HOLDING_TAX,
      ServiceType.DNCC_HOLDING_TAX_2,
      ServiceType.LAND_TAX,
    ],
    UTILITY_BILL_TYPE.ELECTRICITY: [
      ServiceType.DESCO_PREPAID,
      ServiceType.DESCO_POSTPAID,
      ServiceType.DESCO_POSTPAID_2,

      ServiceType.DPDC_POSTPAID,
      ServiceType.DPDC_POSTPAID_2,
      ServiceType.DPDC_POSTPAID_3,
      ServiceType.DPDC_PREPAID,
      ServiceType.DPDC_MISCELLANEOUS,
      ServiceType.DPDC_MISCELLANEOUS_2,

      ServiceType.NESCO_PREPAID,
      ServiceType.NESCO_PREPAID_2,
      ServiceType.NESCO_POSTPAID,
      ServiceType.NESCO_POSTPAID_2,

      ServiceType.REB_PREPAID,
      ServiceType.REB_POSTPAID,
      ServiceType.REB_POSTPAID_2,
      ServiceType.REB_POSTPAID_3,
      ServiceType.REB_POSTPAID_4,
      ServiceType.REB_APPLICATION_FEES,
      ServiceType.REB_JAMANAT,

      ServiceType.BPDB_PREPAID,
      ServiceType.BPDB_PREPAID_2,

      ServiceType.WEST_ZONE_POSTPAID,
      ServiceType.WEST_ZONE_POSTPAID_2,
    ],
    UTILITY_BILL_TYPE.WATER: [
      ServiceType.DHAKA_WASA,
      ServiceType.KHULNA_WASA,
      ServiceType.RAJSHAHI_WASA,
    ],
  };

  /// Function to get the ServiceType from Utility Bill Type and Service Name
  ///
  /// Returns the ServiceType if found, otherwise returns null.
  static dynamic getServiceTypeFromUtilityMap(
    UTILITY_BILL_TYPE utilityType,
    String serviceTypeName,
  ) {
    // Check if the utility bill type exists in the mapping
    if (_utilityToReceiptMapping.containsKey(utilityType)) {
      ServiceType? serviceType = getServiceTypeFromValue(serviceTypeName);

      // If the service code is found, return the service code
      if (serviceType != null && serviceType != ServiceType.UNKNOWN) {
        return getServiceCode(serviceType);
      }
    }
    // Return null if not found
    return null;
  }

  // _____ TrnsType to ServiceType mapping: End _____
}
