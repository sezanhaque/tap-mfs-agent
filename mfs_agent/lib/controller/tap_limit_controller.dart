import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TapLimitController extends GetxController implements GetxService {
  final SharedPreferences sharedPreferences;

  TapLimitController({
    @required this.sharedPreferences,
  });
}
