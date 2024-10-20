class InsuranceConfigDataModel {
    InsuranceConfigDataModel({
        required this.id,
        required this.tcashName,
        required this.code,
        required this.flow,
        required this.instituteId,
        required this.feeTypeId,
        required this.feeTypeName,
        required this.fieldList,
    });

    final int id;
    final String tcashName;
    final String code;
    final int flow;
    final int instituteId;
    final int feeTypeId;
    final String feeTypeName;
    final List<FieldList> fieldList;

    factory InsuranceConfigDataModel.fromJson(Map<String, dynamic> json){ 
        return InsuranceConfigDataModel(
            id: json["id"] ?? 0,
            tcashName: json["tcashName"] ?? "",
            code: json["code"] ?? "",
            flow: json["flow"] ?? 0,
            instituteId: json["instituteId"] ?? 0,
            feeTypeId: json["feeTypeId"] ?? 0,
            feeTypeName: json["feeTypeName"] ?? "",
            fieldList: json["fieldList"] == null ? [] : List<FieldList>.from(json["fieldList"].map((x) => FieldList.fromJson(x))),
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "tcashName": tcashName,
        "code": code,
        "flow": flow,
        "instituteId": instituteId,
        "feeTypeId": feeTypeId,
        "feeTypeName": feeTypeName,
        "fieldList": fieldList.map((x) => x.toJson()).toList(),
    };

}

class FieldList {
    FieldList({
        required this.id,
        required this.active,
        required this.deleted,
        required this.sequence,
        required this.name,
        required this.label,
        required this.type,
        required this.required,
        required this.dataType,
        required this.regex,
        required this.hint,
        required this.options,
    });

    final int id;
    final bool active;
    final bool deleted;
    final int sequence;
    final String name;
    final String label;
    final String type;
    final bool required;
    final String dataType;
    final String regex;
    final String hint;
    final List<Option> options;

    factory FieldList.fromJson(Map<String, dynamic> json){ 
        return FieldList(
            id: json["id"] ?? 0,
            active: json["active"] ?? false,
            deleted: json["deleted"] ?? false,
            sequence: json["sequence"] ?? 0,
            name: json["name"] ?? "",
            label: json["label"] ?? "",
            type: json["type"] ?? "",
            required: json["required"] ?? false,
            dataType: json["dataType"] ?? "",
            regex: json["regex"] ?? "",
            hint: json["hint"] ?? "",
            options: json["options"] == null ? [] : List<Option>.from(json["options"].map((x) => Option.fromJson(x))),
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "active": active,
        "deleted": deleted,
        "sequence": sequence,
        "name": name,
        "label": label,
        "type": type,
        "required": required,
        "dataType": dataType,
        "regex": regex,
        "hint": hint,
        "options": options.map((x) => x.toJson()).toList(),
    };

}

class Option {
    Option({
        required this.name,
        required this.value,
    });

    final String? name;
    final String? value;

    factory Option.fromJson(Map<String, dynamic> json){ 
        return Option(
            name: json["name"] ?? "",
            value: json["value"] ?? "",
        );
    }

    Map<String, dynamic> toJson() => {
        "name": name,
        "value": value,
    };

}
