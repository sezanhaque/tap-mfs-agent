import 'package:agentapp/util/app_enums.dart';

/// Receipt Service enum to maintain which receipt services have been implemented.
enum ServiceType {
  School_Payment,

  // EkPay Service: Start

  DHAKA_WASA,
  KHULNA_WASA,
  BAKHRE,
  WEST_ZONE_POSTPAID,
  PASGE,
  LNTXE,
  JALGE,
  KGDCL,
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

  // Army Recruitment Fees: Start
  MODC,
  // Army Recruitment Fees: End
}

extension ParseToString on ServiceType {
  /// Extension method for Field Types to get the name of the enum value.
  String toShortString() {
    return this.toString().split('.').last;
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

    // EkPay Service: Start

    ServiceType.DHAKA_WASA: "Dhaka WASA",
    ServiceType.KHULNA_WASA: "Khulna WASA",
    ServiceType.BAKHRE: "BAKHRE",
    ServiceType.WEST_ZONE_POSTPAID: "West Zone Postpaid",
    ServiceType.PASGE: "PASGE",
    ServiceType.LNTXE: "LNTXE",
    ServiceType.JALGE: "JALGE",
    ServiceType.KGDCL: "KGDCL",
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

    // Army Recruitment Fees: Start
    ServiceType.MODC: "MODC",
    // Army Recruitment Fees: End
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
  static bool isServiceValueImplemented(String value) {
    return _services.containsValue(value);
  }

  /// Method to get the service code by enum ServiceType key.
  static String? getServiceCode(ServiceType service) {
    return _services[service];
  }

  // _____ TrnsType to ServiceType mapping: Start _____

  /// Map of TrnsType to Receipt ServiceType.
  static final Map<int, ServiceType> _trnsTypeToService = {
    // TrnsType.Insurance.index: ServiceType.School_Payment,
  };

  /// Method to check if a TrnsType is implemented in the mapping of Receipt ServiceType.
  static bool isTrnsTypeImplemented(int trnsType) {
    return _trnsTypeToService.containsKey(trnsType);
  }

  /// Method to get the Receipt Service code by TrnsType.
  static String? getServiceCodeByTrnsType(int trnsType) {
    return getServiceCode(_trnsTypeToService[trnsType]!);
  }

  /// Map of TrnsType to Receipt ServiceType.
  static final Map<UTILITY_BILL_TYPE, ServiceType> _utilityBillTypeToService = {
    // UTILITY_BILL_TYPE.INSURANCE: ServiceType.School_Payment,
  };

  /// Method to check if a TrnsType is implemented in the mapping of Receipt ServiceType.
  static bool isUtilityBillTypeImplemented(UTILITY_BILL_TYPE type) {
    return _utilityBillTypeToService.containsKey(type);
  }

  /// Method to get the Receipt Service code by TrnsType.
  static String? getServiceCodeByUtilityBillType(UTILITY_BILL_TYPE type) {
    return getServiceCode(_utilityBillTypeToService[type]!);
  }
  // _____ TrnsType to ServiceType mapping: End _____
}
