enum CustomerStatus {
  ExistingWithKyc,
  ExistingWithoutKyc,
  NewUser,
  InvalidUserType,
  Default
}

/// Enum value for Dynamic generated Field Types.
enum FIELD_TYPES { text, select, noficationWidget }

extension ParseToString on FIELD_TYPES {
  /// Extension method for Field Types to get the name of the enum value.
  ///
  /// Ex: FIELD_TYPES.text.toShortString() will return 'text'.
  String toShortString() {
    return this.toString().split('.').last;
  }
}

/// Enum for Receipt Option
enum RECEIPT_DOWNLOAD_OPTION { DOWNLOAD, SHARE }

/// Enum for Utility Bill Type
enum UTILITY_BILL_TYPE { INSURANCE, INTERNET }
