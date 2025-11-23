import 'package:firebase_messaging/firebase_messaging.dart';

import '../util/date_time_util.dart';

class FirebaseNotificationModel {
  String title;
  String body;
  String? imageUrl;
  String? MESSAGE_TYPE;
  String? datetime;

  FirebaseNotificationModel({
    required this.title,
    required this.body,
    this.imageUrl,
    this.MESSAGE_TYPE,
    this.datetime,
  });

  factory FirebaseNotificationModel.fromMap(
    Map<String, dynamic> data,
    RemoteNotification? notification,
  ) {
    return FirebaseNotificationModel(
      title:
           (data['title'] as String?) ?? notification?.title ?? 'Notification',
      body: (data['Content'] as String?) ?? notification?.body ?? '',
      imageUrl:
          (data['imageUrl'] as String?) ?? notification?.android?.imageUrl,
      MESSAGE_TYPE: data['MESSAGE_TYPE'] as String?,
      datetime:
          data['datetime'] != null && data['datetime'].toString().isNotEmpty
          ? DateTimeUtil.getCurrentDateTime(
              date: DateTime.tryParse(data['datetime']),
              format: DateTimeUtil.DATE_TIME_FORMAT_1,
            )
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'imageUrl': imageUrl,
      'MESSAGE_TYPE': MESSAGE_TYPE,
      'datetime': datetime,
    };
  }
}