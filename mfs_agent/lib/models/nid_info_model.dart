class NidInfoModel {
  String? referenceId;
  String? nidNo;
  String? dob;
  String? applicantNameBen;
  String? applicantNameEng;
  String? fatherName;
  String? motherName;
  String? spouseName;
  String? address;
  String? postCode;
  String? idFrontImage;
  String? idBackImage;
  String? idFrontName;
  String? idBackName;

  NidInfoModel({
    this.referenceId,
    this.nidNo,
    this.dob,
    this.applicantNameBen,
    this.applicantNameEng,
    this.fatherName,
    this.motherName,
    this.spouseName,
    this.address,
    this.postCode,
    this.idFrontImage,
    this.idBackImage,
    this.idFrontName,
    this.idBackName,
  });

  NidInfoModel.fromJson(Map<String, dynamic> json) {
    referenceId = json['reference_id'];
    nidNo = json['nid_no'];
    dob = json['dob'];
    applicantNameBen = json['applicant_name_ben'];
    applicantNameEng = json['applicant_name_eng'];
    fatherName = json['father_name'];
    motherName = json['mother_name'];
    spouseName = json['spouse_name'];
    address = json['address'];
    postCode = json['post_code'];
    idFrontImage = json['id_front_image'];
    idBackImage = json['id_back_image'];
    idFrontName = json['id_front_name'];
    idBackName = json['id_back_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['reference_id'] = referenceId;
    data['nid_no'] = nidNo;
    data['dob'] = dob;
    data['applicant_name_ben'] = applicantNameBen;
    data['applicant_name_eng'] = applicantNameEng;
    data['father_name'] = fatherName;
    data['mother_name'] = motherName;
    data['spouse_name'] = spouseName;
    data['address'] = address;
    data['post_code'] = postCode;
    data['id_front_image'] = idFrontImage;
    data['id_back_image'] = idBackImage;
    data['id_front_name'] = idFrontName;
    data['id_back_name'] = idBackName;
    return data;
  }
}

// class NidInfoModel {
//   String nidNo;
//   String dob;
//   String applicantNameBen;
//   String applicantNameEng;
//   String fatherName;
//   String motherName;
//   String spouseName;
//   String address;
//   String idFrontImage;
//   String idBackImage;
//   String idFrontName;
//   String idBackName;

//   NidInfoModel({
//     this.nidNo,
//     this.dob,
//     this.applicantNameBen,
//     this.applicantNameEng,
//     this.fatherName,
//     this.motherName,
//     this.spouseName,
//     this.address,
//     this.idFrontImage,
//     this.idBackImage,
//     this.idFrontName,
//     this.idBackName,
//   });

//   NidInfoModel.fromJson(Map<String, dynamic> json) {
//     nidNo = json['nid_no'];
//     dob = json['dob'];
//     applicantNameBen = json['applicant_name_ben'];
//     applicantNameEng = json['applicant_name_eng'];
//     fatherName = json['father_name'];
//     motherName = json['mother_name'];
//     spouseName = json['spouse_name'];
//     address = json['address'];
//     idFrontImage = json['id_front_image'];
//     idBackImage = json['id_back_image'];
//     idFrontName = json['id_front_name'];
//     idBackName = json['id_back_name'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['nid_no'] = this.nidNo;
//     data['dob'] = this.dob;
//     data['applicant_name_ben'] = this.applicantNameBen;
//     data['applicant_name_eng'] = this.applicantNameEng;
//     data['father_name'] = this.fatherName;
//     data['mother_name'] = this.motherName;
//     data['spouse_name'] = this.spouseName;
//     data['address'] = this.address;
//     data['id_front_image'] = this.idFrontImage;
//     data['id_back_image'] = this.idBackImage;
//     data['id_front_name'] = this.idFrontName;
//     data['id_back_name'] = this.idBackName;
//     return data;
//   }
// }
