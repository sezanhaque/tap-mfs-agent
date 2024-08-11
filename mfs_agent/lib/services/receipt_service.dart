enum ServiceType { SchoolPayment }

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
    ServiceType.SchoolPayment: "SchoolPayment"
  };

  /// Method to check if a service is implemented by enum ServiceType key.
  static bool isServiceImplemented(ServiceType service) {
    return _services.containsKey(service);
  }

  /// Method to get the service code by enum ServiceType key.
  static String getServiceCode(ServiceType service) {
    return _services[service];
  }
}
