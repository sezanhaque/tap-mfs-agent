import 'package:mfs_agent/data/model/response/language_model.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:flutter/material.dart';

class LanguageRepo {
  List<LanguageModel> getAllLanguages({BuildContext context}) {
    return AppConstants.languages;
  }
}
