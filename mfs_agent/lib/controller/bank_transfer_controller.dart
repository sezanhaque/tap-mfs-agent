import 'package:agentapp/data/repository/bank_transfer_repo.dart';
import 'package:agentapp/models/bank_transfer/bank_transfer_model.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:get/instance_manager.dart';

class BankTransferController extends GetxController {
  static final BankTransferController to = Get.find<BankTransferController>();

  final BankTransferRepo bankTransferRepo;

  BankTransferController({required this.bankTransferRepo});

  RxList<BankTransferModel> bankTransferList = <BankTransferModel>[].obs;
  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;

  List<BankTransferModel> demoData = <BankTransferModel>[
    BankTransferModel(
        bankCode: "240",
        bankName: "Trust Bank",
        bankShortName: "TBL",
        logo: "https://api.bdkepler.com/images/biller-icon/Trust_bank_logo.jpg",
        accountType: "Bank",
        addMoneyVisibility: true,
        transferMoneyVisibility: true,
        addMoneyLinkRequired: false,
        transferMoneyLinkRequired: false,
        directConnect: false),
    BankTransferModel(
        bankCode: "060",
        bankName: "Brac Bank",
        bankShortName: "BBL",
        logo: "https://api.bdkepler.com/images/biller-icon/Brac_bank_logo.png",
        accountType: "Bank",
        addMoneyLinkRequired: false,
        transferMoneyVisibility: true,
        addMoneyVisibility: false,
        transferMoneyLinkRequired: false,
        directConnect: false),
    BankTransferModel(
        bankCode: "225",
        bankName: "City Bank",
        bankShortName: "CBL",
        logo: "https://api.bdkepler.com/images/biller-icon/cbl.png",
        accountType: "Bank",
        addMoneyLinkRequired: false,
        transferMoneyVisibility: true,
        addMoneyVisibility: false,
        transferMoneyLinkRequired: false,
        directConnect: false)
  ];

  Future<void> fetchBankTransferList() async {
    try {
      isLoading.value = true;

      // Simulate a network call to fetch bank transfer list
      bankTransferList.clear();
      await Future.delayed(const Duration(seconds: 3), () {
        bankTransferList.addAll(demoData);
      });
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
