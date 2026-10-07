import 'package:agentapp/controller/localization_controller.dart';
import 'package:agentapp/data/model/response/config_model.dart';
import 'package:agentapp/data/repository/splash_repo.dart';
import 'package:agentapp/models/force_update/force_update_config_response.dart';
import 'package:agentapp/presentation/app_update/app_update_gate_service.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SplashController extends GetxController implements GetxService {
  final SplashRepo splashRepo;
  SplashController({required this.splashRepo});

  ConfigModel? _configModel;
  final DateTime _currentTime = DateTime.now();
  bool _firstTimeConnectionCheck = true;

  ConfigModel? get configModel => _configModel;
  DateTime get currentTime => _currentTime;
  bool get firstTimeConnectionCheck => _firstTimeConnectionCheck;

  Future<bool> getConfigData() async {
    Response response = await splashRepo.getConfigData();
    bool isSuccess = false;
    if (response.statusCode == 200) {
      _configModel = ConfigModel.fromJson(response.body);
      isSuccess = true;
    } else {
      isSuccess = false;
    }
    update();
    return isSuccess;
  }

  /// Fetches the service config and raises the force update / maintenance
  /// gate when needed. Returns true when the app is blocked, so splash must not
  /// navigate on. Any failure lets the user through — ports the Customer App's
  /// `SplashActivity.processForceUpdateWithConfigInfo`.
  Future<bool> checkAppUpdateGate() async {
    try {
      final config = await splashRepo.getForceUpdateConfig();
      final gate = await _resolveAppUpdateGate(config);
      if (gate == null) return false;
      Get.find<AppUpdateGateService>().show(gate);
      return true;
    } catch (e) {
      debugPrint('SplashController: force update config failed: $e');
      return false;
    }
  }

  Future<AppUpdateGate?> _resolveAppUpdateGate(
    ForceUpdateConfigResponse config,
  ) async {
    final clientConfig = config.clientConfig;

    if (clientConfig?.forceUpdateEnabled == true) {
      // No Huawei detection in the app, so every Android device reads `android`.
      final platformConfig = GetPlatform.isIOS
          ? clientConfig?.forceUpdateList?.ios
          : clientConfig?.forceUpdateList?.android;
      final currentVersion = (await PackageInfo.fromPlatform()).version;
      if (isVersionLower(currentVersion, platformConfig?.forceUpdateVersion) ||
          isVersionBlacklisted(
            currentVersion,
            platformConfig?.blacklistVersion,
          )) {
        return ForceUpdateGate(platformConfig?.link);
      }
      return null;
    }

    final serviceInfo = config.serverConfig?.serviceInfo;
    if (serviceInfo?.isServiceAvailable == false) {
      final isBangla =
          AppConstants
              .languages[Get.find<LocalizationController>().selectedIndex]
              .languageCode ==
          'bn';
      final message = isBangla
          ? serviceInfo?.notificationMessageBn
          : serviceInfo?.notificationMessageEn;
      return MaintenanceGate(message ?? '');
    }
    return null;
  }

  Future<bool> initSharedData() {
    return splashRepo.initSharedData();
  }

  Future<bool> removeSharedData() {
    return splashRepo.removeSharedData();
  }

  String? getUserMobileNumber() {
    return splashRepo.getUserMobileNumber();
  }

  bool shouldGoToLoginScreen() {
    return splashRepo.shouldGoToLoginScreen();
  }

  void clearRegDone() {
    splashRepo.clearRegDone();
  }

  bool showIntro() {
    return splashRepo.showIntro();
  }

  void setIntro(bool intro) {
    splashRepo.setIntro(intro);
  }

  bool isRestaurantClosed() {
    DateTime open = DateFormat('hh:mm').parse('');
    DateTime close = DateFormat('hh:mm').parse('');
    DateTime openTime = DateTime(
      _currentTime.year,
      _currentTime.month,
      _currentTime.day,
      open.hour,
      open.minute,
    );
    DateTime closeTime = DateTime(
      _currentTime.year,
      _currentTime.month,
      _currentTime.day,
      close.hour,
      close.minute,
    );
    if (closeTime.isBefore(openTime)) {
      closeTime = closeTime.add(Duration(days: 1));
    }
    if (_currentTime.isAfter(openTime) && _currentTime.isBefore(closeTime)) {
      return false;
    } else {
      return true;
    }
  }

  void setFirstTimeConnectionCheck(bool isChecked) {
    _firstTimeConnectionCheck = isChecked;
  }
}

/// True when [current] is semantically lower than [required] (`2.0.9` <
/// `2.0.17` < `2.1.0`). Missing parts count as 0; null/empty [required] never
/// forces an update.
@visibleForTesting
bool isVersionLower(String current, String? required) {
  if (required == null || required.trim().isEmpty) return false;
  final a = _versionParts(current);
  final b = _versionParts(required);
  final length = a.length > b.length ? a.length : b.length;
  for (var i = 0; i < length; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x < y;
  }
  return false;
}

/// True when [current] is listed in the comma-separated [blacklist].
@visibleForTesting
bool isVersionBlacklisted(String current, String? blacklist) {
  if (blacklist == null || blacklist.trim().isEmpty) return false;
  return blacklist.split(',').any((v) => v.trim() == current.trim());
}

List<int> _versionParts(String version) => version
    .trim()
    .split('.')
    .map((part) => int.tryParse(part.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
    .toList();
