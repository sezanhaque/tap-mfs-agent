import 'package:agentapp/data/model/response/notification_model.dart';
import 'package:agentapp/data/repository/notification_repo.dart';
import 'package:get/get.dart';

class NotificationController extends GetxController implements GetxService {
  final NotificationRepo notificationRepo;
  NotificationController({required this.notificationRepo});

  List<NotificationModel>? _notificationList;
  List<NotificationModel>? get notificationList => _notificationList;

  Future<void> getNotificationList() async {
    Response response = await notificationRepo.getNotificationList();
    if (response.statusCode == 200) {
      _notificationList = [];
      List<dynamic> notifications = response.body.reversed.toList();
      for (var notification in notifications) {
        _notificationList!.add(NotificationModel.fromJson(notification));
      }
    }
    update();
  }
}
