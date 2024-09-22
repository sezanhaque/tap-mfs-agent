class RegOtherInfo {
  String? shopName = "";
  String? shopType = "";
  String? shopAddress = "";
  String? division = "";
  String? district = "";
  String? upazilla = "";
  String? unionName = "";
  String? contactNumber = "";
  String? tradeLicenceNumber = "";
  String? tinNumber = "";
  String? email = "";

  RegOtherInfo({
    this.shopName,
    this.shopType,
    this.shopAddress,
    this.division,
    this.district,
    this.upazilla,
    this.unionName,
    this.contactNumber,
    this.tradeLicenceNumber,
    this.tinNumber,
    this.email,
  });

  RegOtherInfo.fromJson(Map<String, dynamic> json) {
    shopName = json['shop_name'];
    shopType = json['shop_type'];
    shopAddress = json['shop_address'];
    division = json['division'];
    district = json['district'];
    upazilla = json['upazilla'];
    unionName = json['union_name'];
    contactNumber = json['contact_number'];
    tradeLicenceNumber = json['trade_licence_number'];
    tinNumber = json['tin_number'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['shop_name'] = this.shopName;
    data['shop_type'] = this.shopType;
    data['shop_address'] = this.shopAddress;
    data['division'] = this.division;
    data['district'] = this.district;
    data['upazilla'] = this.upazilla;
    data['union_name'] = this.unionName;
    data['contact_number'] = this.contactNumber;
    data['trade_licence_number'] = this.tradeLicenceNumber;
    data['tin_number'] = this.tinNumber;
    data['email'] = this.email;
    return data;
  }
}
