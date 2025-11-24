// ignore_for_file: camel_case_types

enum CustomerStatus {
  ExistingWithKyc,
  ExistingWithoutKyc,
  NewUser,
  InvalidUserType,
  Default,
}

/// Enum value for Dynamic generated Field Types.
enum FIELD_TYPES { text, select, noficationWidget }

extension ParseToString on FIELD_TYPES {
  /// Extension method for Field Types to get the name of the enum value.
  ///
  /// Ex: FIELD_TYPES.text.toShortString() will return 'text'.
  String toShortString() {
    return toString().split('.').last;
  }
}
