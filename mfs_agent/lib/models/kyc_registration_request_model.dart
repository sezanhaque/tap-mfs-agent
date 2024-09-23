class KycRegistrationRequestModel {
  KycRegistrationRequestModel({
    required this.purpose,
    required this.additionalInformation,
    required this.nidNo,
    required this.dob,
    required this.applicantNameBen,
    required this.applicantNameEng,
    required this.fatherName,
    required this.motherName,
    required this.spouseName,
    required this.presAddress,
    required this.permAddress,
    required this.idFrontName,
    required this.idBackName,
    required this.gender,
    required this.profession,
    required this.nominee,
    required this.nomineeRelation,
    required this.mobileNumber,
    required this.applicantPhoto,
  });

  final String purpose;
  final String additionalInformation;
  final String nidNo;
  final String dob;
  final String applicantNameBen;
  final String applicantNameEng;
  final String fatherName;
  final String motherName;
  final String spouseName;
  final String presAddress;
  final String permAddress;
  final String idFrontName;
  final String idBackName;
  final String gender;
  final String profession;
  final String nominee;
  final String nomineeRelation;
  final String mobileNumber;
  final String applicantPhoto;

  factory KycRegistrationRequestModel.fromJson(Map<String, dynamic> json) {
    return KycRegistrationRequestModel(
      purpose: json["purpose"] ?? "None",
      additionalInformation: json["additional_information"] ?? "None",
      nidNo: json["nid_no"] ?? "",
      dob: json["dob"] ?? "",
      applicantNameBen: json["applicant_name_ben"] ?? "",
      applicantNameEng: json["applicant_name_eng"] ?? "",
      fatherName: json["father_name"] ?? "",
      motherName: json["mother_name"] ?? "",
      spouseName: json["spouse_name"] ?? "",
      presAddress: json["pres_address"] ?? "",
      permAddress: json["perm_address"] ?? "",
      idFrontName: json["id_front_name"] ?? "",
      idBackName: json["id_back_name"] ?? "",
      gender: json["gender"] ?? "None",
      profession: json["profession"] ?? "None",
      nominee: json["nominee"] ?? "",
      nomineeRelation: json["nominee_relation"] ?? "",
      mobileNumber: json["mobile_number"] ?? "",
      applicantPhoto: json["applicant_photo"] ?? "",
    );
  }

  Map<String, String> toJson() => {
        "purpose": purpose,
        "additional_information": additionalInformation,
        "nid_no": nidNo,
        "dob": dob,
        "applicant_name_ben": applicantNameBen,
        "applicant_name_eng": applicantNameEng,
        "father_name": fatherName,
        "mother_name": motherName,
        "spouse_name": spouseName,
        "pres_address": presAddress,
        "perm_address": permAddress,
        "id_front_name": idFrontName,
        "id_back_name": idBackName,
        "gender": gender,
        "profession": profession,
        "nominee": nominee,
        "nominee_relation": nomineeRelation,
        "mobile_number": mobileNumber,
        "applicant_photo": applicantPhoto,
      };
}
