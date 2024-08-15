enum ServiceType {
  SchoolPayment,

  // EkPay Service: Start

  DhakaWASA,
  KhulnaWASA,
  BAKHRE,
  WestZonePostpaid,
  PASGE,
  LNTXE,
  JALGE,
  RWASA,
  EPORCHA,
  EMUT,
  NSDA,

  // EkPay Service: End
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
  static final Map<ServiceType, String> _services = {
    ServiceType.SchoolPayment: "School Payment",

    // EkPay Service: Start

    ServiceType.DhakaWASA: "Dhaka WASA",
    ServiceType.KhulnaWASA: "Khulna WASA",
    ServiceType.BAKHRE: "BAKHRE",
    ServiceType.WestZonePostpaid: "West Zone Postpaid",
    ServiceType.PASGE: "PASGE",
    ServiceType.LNTXE: "LNTXE",
    ServiceType.JALGE: "JALGE",
    ServiceType.RWASA: "RWASA",
    ServiceType.EPORCHA: "EPORCHA",
    ServiceType.EMUT: "EMUT",
    ServiceType.NSDA: "NSDA",

    // EkPay Service: End
  };

  /// Method to check if a service Key is implemented.
  static bool isServiceKeyImplemented(ServiceType service) {
    return _services.containsKey(service);
  }

  /// Method to check if a service Value is implemented.
  static bool isServiceValueImplemented(String value) {
    return _services.containsValue(value);
  }

  /// Method to get the service code by enum ServiceType key.
  static String getServiceCode(ServiceType service) {
    return _services[service];
  }
}
