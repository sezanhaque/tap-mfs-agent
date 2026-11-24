import 'package:agentapp/src/core/receipt/data/models/receipt_details_response_data_model.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';

/// Maps Agent's `/receipt_download` response onto the receipt_kit model:
/// empty sections are dropped, null label/value/title become '', and a
/// blank logo becomes null.
ReceiptData toReceiptData(ReceiptDetailsResponseDataModel model) {
  final logo = model.logo;
  return ReceiptData(
    logoUrl: (logo == null || logo.trim().isEmpty) ? null : logo,
    sections: [
      for (final section in model.billingData ?? const [])
        if (section.billDetails?.isNotEmpty ?? false)
          ReceiptSection(
            title: section.title ?? '',
            rows: [
              for (final detail in section.billDetails!)
                ReceiptRow(
                  label: detail.label ?? '',
                  value: detail.value ?? '',
                ),
            ],
          ),
    ],
  );
}

/// Same rule as the old receipt screen.
bool isReceiptErrorResponse(ReceiptDetailsResponseDataModel model) =>
    model.responseType == 'ERROR' ||
    model.responseCode == '501' ||
    model.responseCode == '101';
