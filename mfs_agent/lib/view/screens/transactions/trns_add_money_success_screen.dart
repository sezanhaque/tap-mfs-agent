import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrnsAddMoneySuccessScreen extends StatefulWidget {
  const TrnsAddMoneySuccessScreen({super.key});

  @override
  State<TrnsAddMoneySuccessScreen> createState() =>
      _TrnsAddMoneySuccessScreenState();
}

class _TrnsAddMoneySuccessScreenState extends State<TrnsAddMoneySuccessScreen> {
  String _accountNumber = '';
  String _accountHolderName = '';
  double _amount = 0.0;
  double _transactionFee = 0.0;
  double _totalAmount = 0.0;
  String _transactionId = '';
  String _transactionDate = '';
  String _message = '';
  String _bankName = '';

  @override
  void initState() {
    super.initState();

    if (Get.arguments != null) {
      _accountNumber = Get.arguments['accountNumber'] ?? '';
      _accountHolderName = Get.arguments['accountHolderName'] ?? '';
      _amount = Get.arguments['amount'] ?? 0.0;
      _transactionFee = Get.arguments['transactionFee'] ?? 0.0;
      _totalAmount = Get.arguments['totalAmount'] ?? 0.0;
      _transactionId =
          Get.arguments['transactionId'] ??
          'TXN${DateTime.now().millisecondsSinceEpoch}';
      _message =
          Get.arguments['message'] ?? 'Your money has been added successfully';
      _bankName = Get.arguments['bankName'] ?? 'Trust Bank';
    }

    final now = DateTime.now();
    _transactionDate =
        '${now.day.toString().padLeft(2, '0')} ${_getMonthName(now.month)} ${now.year}, ${_formatTime(now)}';
  }

  String _getMonthName(int month) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month];
  }

  String _formatTime(DateTime time) {
    int hour = time.hour;
    String period = hour >= 12 ? 'PM' : 'AM';
    hour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '${hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} $period';
  }

  void _onDonePressed() {
    Navigator.of(Get.context!).popUntil((route) {
      return route.settings.name == '/trns_add_money_screen' || route.isFirst;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: Dimensions.PADDING_SIZE_EXTRA_LARGE),

                      // Success Icon
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_circle,
                          size: 70,
                          color: Colors.green[600],
                        ),
                      ),

                      SizedBox(height: Dimensions.PADDING_SIZE_LARGE),

                      // Success Title
                      Text(
                        'Transaction Successful!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),

                      SizedBox(height: Dimensions.PADDING_SIZE_SMALL),

                      // Success Message
                      Text(
                        _message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                          color: Colors.grey[600],
                        ),
                      ),

                      SizedBox(height: Dimensions.PADDING_SIZE_EXTRA_LARGE),

                      // Amount Card
                      Container(
                        padding: EdgeInsets.all(Dimensions.PADDING_SIZE_LARGE),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              PrimaryColor,
                              PrimaryColor.withValues(alpha: 0.8),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(15.0),
                          boxShadow: [
                            BoxShadow(
                              color: PrimaryColor.withValues(alpha: 0.3),
                              spreadRadius: 2,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Amount Added',
                              style: TextStyle(
                                fontSize: Dimensions.FONT_SIZE_SMALL,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              '${_totalAmount.toStringAsFixed(2)} BDT',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Dimensions.PADDING_SIZE_LARGE),

                      // Transaction Details Card
                      Container(
                        padding: EdgeInsets.all(
                          Dimensions.PADDING_SIZE_DEFAULT,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15.0),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.1),
                              spreadRadius: 1,
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Transaction Details',
                              style: TextStyle(
                                fontSize: Dimensions.FONT_SIZE_LARGE,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                            Divider(),
                            SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
                            _buildDetailRow('Transaction ID', _transactionId),
                            SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                            _buildDetailRow('Bank', 'Trust Bank'),
                            SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                            _buildDetailRow('Account Number', _accountNumber),
                            SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                            _buildDetailRow(
                              'Account Holder',
                              _accountHolderName,
                            ),
                            SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                            _buildDetailRow(
                              'Amount',
                              '${_amount.toStringAsFixed(2)} BDT',
                            ),
                            SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                            _buildDetailRow(
                              'Transaction Fee',
                              '${_transactionFee.toStringAsFixed(2)} BDT',
                            ),
                            SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
                            Divider(),
                            SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
                            _buildDetailRow(
                              'Total Amount',
                              '${_totalAmount.toStringAsFixed(2)} BDT',
                              isBold: true,
                            ),
                            SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
                            _buildDetailRow('Date & Time', _transactionDate),
                          ],
                        ),
                      ),

                      SizedBox(height: Dimensions.PADDING_SIZE_EXTRA_LARGE),
                    ],
                  ),
                ),
              ),
            ),

            // Done Button at bottom
            Container(
              padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.2),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _onDonePressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PrimaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Done',
                    style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              color: Colors.grey[600],
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              color: Colors.black87,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
