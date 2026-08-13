/// Single place the currency symbol and money formatting live, so screens do
/// not each hardcode `৳` next to their own `toStringAsFixed` call.
const String kCurrencySymbol = '৳';

String formatMoney(double amount) =>
    '$kCurrencySymbol ${amount.toStringAsFixed(2)}';

/// For values that already arrived as a formatted string (e.g. a balance the
/// backend sent pre-rounded).
String formatMoneyText(String amount) => '$kCurrencySymbol $amount';
