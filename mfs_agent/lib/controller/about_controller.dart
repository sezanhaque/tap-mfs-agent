import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AboutController extends GetxController implements GetxService {
  final SharedPreferences sharedPreferences;
  String webViewUrl = "";
  String title = "";

  AboutController({
    @required this.sharedPreferences,
  });
}
