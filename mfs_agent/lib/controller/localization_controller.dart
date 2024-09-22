import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationController extends GetxController {
  final SharedPreferences sharedPreferences;

  LocalizationController({required this.sharedPreferences}) {
    loadCurrentLanguage();
  }

  Locale _locale = Locale(
    AppConstants.languages[0].languageCode!,
    AppConstants.languages[0].countryCode,
  );

  int _selectedIndex = 0;

  Locale get locale => _locale;

  int get selectedIndex => _selectedIndex;

  void setLanguage(Locale locale) {
    Get.updateLocale(locale);
    _locale = locale;

    saveLanguage(_locale);
    update();
  }

  void setSelectIndex(int index) {
    _selectedIndex = index;
    update();
  }

  void loadCurrentLanguage() async {
    _locale = Locale(
        sharedPreferences.getString(AppConstants.LANGUAGE_CODE) ??
            AppConstants.languages[0].languageCode!,
        sharedPreferences.getString(AppConstants.COUNTRY_CODE) ??
            AppConstants.languages[0].countryCode);
    for (int index = 0; index < AppConstants.languages.length; index++) {
      if (_locale.languageCode == AppConstants.languages[index].languageCode) {
        _selectedIndex = index;
        break;
      }
    }
    update();
  }

  void saveLanguage(Locale locale) async {
    sharedPreferences.setString(
        AppConstants.LANGUAGE_CODE, locale.languageCode);
    sharedPreferences.setString(AppConstants.COUNTRY_CODE, locale.countryCode!);
  }

  int getNewIndex() {
    return (1 - _selectedIndex);
  }

  void toggleLanguage() {
    int newIndex = getNewIndex();
    if (isNewIndexValid(newIndex)) {
      setSelectIndex(newIndex);
      setLanguage(
        Locale(
          AppConstants.languages[selectedIndex].languageCode!,
          AppConstants.languages[selectedIndex].countryCode,
        ),
      );
    } else {
      showCustomSnackBar('something_went_wrong'.tr);
    }
  }

  bool isNewIndexValid(int newIndex) {
    return AppConstants.languages.length > 0 &&
        (newIndex > -1 && newIndex < AppConstants.languages.length);
  }
}
