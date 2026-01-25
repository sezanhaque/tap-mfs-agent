// ignore_for_file: camel_case_types

import 'package:agentapp/services/utility_bill_service.dart';

/// Receipt Service enum to maintain which receipt services have been implemented.
enum ServiceType {
  School_Payment,

  // DESCO Service: Start

  DESCO_POSTPAID,

  // DESCO Service: End

  // EkPay Service: Start

  DHAKA_WASA,
  KHULNA_WASA,
  WEST_ZONE_POSTPAID,
  LNTXE,

  // Gas Service: Start
  JALGE,
  PASGE,
  BAKHRE,
  KGDCL,
  // Gas Service: End

  RWASA,
  EPORCHA,
  EMUT,
  NSDA,

  // EkPay Service: End

  // NESCO Electricity Bill: Start
  NESCO_PREPAID,
  NESCO_POSTPAID,
  NESWS,
  // NESCO Electricity Bill: End

  // GOVT Fees: Start
  DNCC_TRADE_LICENSE,
  DNCC_HOLDING_TAX,
  LAND_TAX,
  // GOVT Fees: End

  // Army Recruitment Fees: Start
  MODC,
  // Army Recruitment Fees: End

  UNKNOWN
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

    ServiceType.DESCO_POSTPAID: "DESCO",

    // EkPay Service: Start

    ServiceType.DHAKA_WASA: "Dhaka WASA",
    ServiceType.KHULNA_WASA: "Khulna WASA",
    ServiceType.WEST_ZONE_POSTPAID: "West Zone Postpaid",
    ServiceType.LNTXE: "LNTXE",

    // Gas Service: Start
    ServiceType.JALGE: "JALGE",
    ServiceType.PASGE: "PASGE",
    ServiceType.BAKHRE: "BAKHRE",
    ServiceType.KGDCL: "KGDCL",
    // Gas Service: End

    ServiceType.RWASA: "RWASA",
    ServiceType.EPORCHA: "EPORCHA",
    ServiceType.EMUT: "EMUT",
    ServiceType.NSDA: "NSDA",

    // EkPay Service: End

    // NESCO Electricity Bill: Start

    ServiceType.NESCO_PREPAID: "NESPR",
    ServiceType.NESCO_POSTPAID: "NESCO",
    ServiceType.NESWS: "NESWS",

    // NESCO Electricity Bill: End

    // GOVT Fees: Start
    ServiceType.DNCC_TRADE_LICENSE: "DNCCTradeLicense",
    ServiceType.DNCC_HOLDING_TAX: "DNCCHoldingTax",
    ServiceType.LAND_TAX: "LNTX",
    // GOVT Fees: End

    // Army Recruitment Fees: Start
    ServiceType.MODC: "MODC",
    // Army Recruitment Fees: End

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
      ServiceType.DNCC_HOLDING_TAX,
      ServiceType.LAND_TAX
    ],
  };

  /// Function to get the ServiceType from Utility Bill Type and Service Name
  ///
  /// Returns the ServiceType if found, otherwise returns null.
  static dynamic getServiceTypeFromUtilityMap(
      UTILITY_BILL_TYPE utilityType, String serviceTypeName) {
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
