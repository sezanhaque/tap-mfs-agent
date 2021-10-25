import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/repository/statement_repo.dart';

class StatementController extends GetxController implements GetxService {
  final StatementRepo statementRepo;
  StatementController({@required this.statementRepo});

  Future<Response> getStatement() async {
    return statementRepo.getStatementData();
  }
}
