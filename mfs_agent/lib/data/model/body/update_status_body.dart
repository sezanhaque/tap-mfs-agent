class UpdateStatusBody {
  String? token;
  int? orderId;
  String? status;
  String method = 'put';

  UpdateStatusBody({this.token, this.orderId, this.status});

  UpdateStatusBody.fromJson(Map<String, dynamic> json) {
    token = json['token'];
    orderId = json['order_id'];
    status = json['status'];
    status = json['_method'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['token'] = token;
    data['order_id'] = orderId;
    data['status'] = status;
    data['_method'] = method;
    return data;
  }
}
