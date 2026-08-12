class DeviceInfo {
  String? appVersionName;
  String? deviceId;
  String? osName;
  String? osVersion;
  String? manufacturer;
  String? osFirmWireBuild;
  String? modelName;
  String? firebaseDeviceToken;
  int? rootDevice;
  String? deviceInfoSignature;

  DeviceInfo({
    this.appVersionName = "",
    this.deviceId,
    this.osName,
    this.osVersion,
    this.manufacturer,
    this.osFirmWireBuild = "",
    this.modelName,
    this.firebaseDeviceToken = "",
    this.rootDevice,
    this.deviceInfoSignature = "",
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['appVersionName'] = appVersionName;
    data['deviceId'] = deviceId;
    data['osName'] = osName;
    data['osVersion'] = osVersion;
    data['manufacturer'] = manufacturer;
    data['OSFirmwareBuild'] = osFirmWireBuild;
    data['osFirmWireBuild'] = osFirmWireBuild;
    data['modelName'] = modelName;
    data['firebaseDeviceToken'] = firebaseDeviceToken;
    data['rootDevice'] = rootDevice;
    data['deviceInfoSignature'] = deviceInfoSignature;
    return data;
  }
}
