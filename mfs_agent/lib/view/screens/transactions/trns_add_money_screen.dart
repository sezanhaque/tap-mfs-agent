import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrnsAddMoneyScreen extends StatefulWidget {
  const TrnsAddMoneyScreen({super.key});

  @override
  State<TrnsAddMoneyScreen> createState() => _TrnsAddMoneyScreenState();
}

class _TrnsAddMoneyScreenState extends State<TrnsAddMoneyScreen> {

  final List<SavedAccount> savedAccounts = [
    SavedAccount(
      accountNumber: '1234567890',
      accountHolderName: 'John Doe',
      bankLogo: 'assets/image/bank_logo.png', // Replace with actual asset
    ),
    SavedAccount(
      accountNumber: '9876543210',
      accountHolderName: 'Jane Smith',
      bankLogo: 'assets/image/bank_logo.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(
        title: 'add_money'.tr,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bank Info Section
              _buildBankInfoSection(),
              
              SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
              
              // New Account Section
              _buildNewAccountSection(),
              
              SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
              
              // Saved Accounts Section
              if (savedAccounts.isNotEmpty) _buildSavedAccountsSection()
              else _buildEmptyAccountsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBankInfoSection() {
    return Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/image/tbl_thumb.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(width: Dimensions.PADDING_SIZE_DEFAULT),
          Expanded(
            child: Text(
              'Trust Bank',
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewAccountSection() {
    return Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter your Trust Bank account details',
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: Dimensions.PADDING_SIZE_DEFAULT),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                Get.toNamed(RouteHelper.getAddMoneyAccountInputScreen());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: PrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                elevation: 0,
              ),
              child: Text(
                'NEW ACCOUNT',
                style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedAccountsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Saved Accounts',
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            // Optional: Delete/Edit button
            // TextButton(
            //   onPressed: () {},
            //   child: Text(
            //     'Delete',
            //     style: TextStyle(color: Colors.red),
            //   ),
            // ),
          ],
        ),
        
        SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
        
        Divider(thickness: 1, color: Colors.grey[300]),
        
        SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
        
        // Accounts List
        ListView.separated(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: savedAccounts.length,
          separatorBuilder: (context, index) => SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
          itemBuilder: (context, index) {
            final account = savedAccounts[index];
            return _buildAccountItem(account);
          },
        ),
      ],
    );
  }

  Widget _buildAccountItem(SavedAccount account) {
    return InkWell(
      onTap: () {
        print('Selected account: ${account.accountNumber}');
      },
      child: Container(
        padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            // Bank Logo
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.account_balance,
                size: 24,
                color: PrimaryColor,
              ),
            ),
            SizedBox(width: Dimensions.PADDING_SIZE_DEFAULT),
            // Account Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.accountNumber,
                    style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    account.accountHolderName,
                    style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            // Arrow Icon
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyAccountsSection() {
    return Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.orange[700],
            size: 24,
          ),
          SizedBox(width: Dimensions.PADDING_SIZE_DEFAULT),
          Expanded(
            child: Text(
              'No Linked Bank Accounts',
              style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w600,
                color: Colors.orange[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SavedAccount {
  final String accountNumber;
  final String accountHolderName;
  final String bankLogo;

  SavedAccount({
    required this.accountNumber,
    required this.accountHolderName,
    required this.bankLogo,
  });
}
