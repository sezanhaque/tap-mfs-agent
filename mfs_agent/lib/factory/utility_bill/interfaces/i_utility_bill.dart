import 'package:agentapp/services/utility_bill_service.dart';

/// Interface for utility bill service.
///
/// This interface will be used to define the methods that will be used in the utility bill screens.
///
/// @author: Sayedul Haque Sarker
///
/// @email: sezansarker@gmail.com
abstract class IUtilityBill {
  /// Method to get the utility bill type.
  UTILITY_BILL_TYPE get type;

  /// Get utility billerCode for requesting /api/v1/utility/partners-with-config
  String get billerCode;

  /// Method to get the app bar title for the utility bill screen.
  String get appBarTitle;

  /// Method to get the search bar header name.
  String get searchBarHeaderName;

  /// Method to get the search bar hint text.
  String get searchBarHintText;

  /// Method to get the service name for requesting the api based on the transaction type.
  ///
  /// This will be used in utility bill list screen to get bill details.
  ///
  /// For example, if the transaction type is insurance, then we will call /api/insurance/v1/fetch-bill'.
  ///
  /// If the transaction type is internet, then we will call /api/internet/v1/fetch-bill.
  String get getServiceNameForRequestApi;

  /// Method to get the input amounts for the utility bill input amounts screen.
  List<int> get inputAmounts;

  /// Method to get the input amounts footer button text for the utility bill input amounts screen.
  String get inputAmountsFooterButtonText;

  /// Method to get info title in utility bill confirm screen.
  String get infoTitle;

  /// Method to get the utility bill confirm screen footer button text.
  String confirmScreenFooterButtonText(
      {required bool shouldGoToInputAmountsScreen});

  /// Get success dialog description text
  ///
  /// It will show in the Success Dialog of Utility Bill Payment.
  String get successDialogDescriptionText;
}
