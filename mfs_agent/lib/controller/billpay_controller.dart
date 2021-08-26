import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/repository/billspay_repo.dart';

class BillPayController extends GetxController implements GetxService {
  final BillPayRepo billPayRepo;

  BillPayController({@required this.billPayRepo});
}
