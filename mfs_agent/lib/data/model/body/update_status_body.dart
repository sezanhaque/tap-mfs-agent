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
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['token'] = this.token;
    data['order_id'] = this.orderId;
    data['status'] = this.status;
    data['_method'] = this.method;
    return data;
  }
}
