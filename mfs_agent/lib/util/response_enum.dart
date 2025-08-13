/// Enum for different statuses with associated integer values
enum Status {
  success(200),
  error(400),
  loading(412),
  noInternet(411),
  sessionTimeout(401),
  clearWallet(406),
  otpExpired(410),
  clearAndGotoStart(409),
  nidAlreadyExist(111),
  networkError(420),
  warning(300);

  final int value;
  const Status(this.value);
}

/// Enum for status codes with associated string values
enum StatusCode {
  success("000"),
  error("101");

  final String value;
  const StatusCode(this.value);

  /// Method to parse a string to a StatusCode enum
  static StatusCode parse(String status) {
    return StatusCode.values.firstWhere(
      (e) => e.value == status,
      orElse: () => StatusCode.error,
    );
  }
}
