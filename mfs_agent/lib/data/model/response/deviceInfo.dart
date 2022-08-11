class DeviceInfo {
  String deviceUnqId;
  String osName;
  String osVersion;
  String manufacturer;
  String osFirmWireBuild;
  String modelName;
  String firebaseDeviceToken;
  int rootDevice;
  String deviceInfoSignature;

  DeviceInfo(
      {this.deviceUnqId,
        this.osName,
        this.osVersion,
        this.manufacturer,
        this.osFirmWireBuild,
        this.modelName,
        this.firebaseDeviceToken,
        this.rootDevice,
        this.deviceInfoSignature});



  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['deviceUnqId'] = this.deviceUnqId;
    data['osName'] = this.osName;
    data['osVersion'] = this.osVersion;
    data['manufacturer'] = this.manufacturer;
    data['osFirmWireBuild'] = this.osFirmWireBuild;
    data['modelName'] = this.modelName;
    data['firebaseDeviceToken'] = this.firebaseDeviceToken;
    data['rootDevice'] = this.rootDevice;
    data['deviceInfoSignature'] = this.deviceInfoSignature;
    return data;
  }
}
