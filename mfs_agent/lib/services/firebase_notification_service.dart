import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

import '../firebase_options.dart';
import '../helper/colors_utils.dart';
import '../helper/ui_utils.dart';
import '../models/firebase_notification_model.dart';
import '../util/notification_constants.dart';

// Public alias for registering from main.dart (top-level & discoverable by VM)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint(
    '📩 Initializing Firebase for background message firebaseMessagingBackgroundHandler...',
  );

  debugPrint('📩 Background message: ${message.messageId}');

  // Build and display a local notification from data-only payloads as the OS won't show them automatically.
  await FirebaseNotificationService.instance._initLocal();

  debugPrint('🔔 Showing background notification: ${message.messageId}');
  await FirebaseNotificationService.instance._showNotification(message);
}

/// Firebase Notification Service
///
/// | State      | How to create and show notification                                                                                             |
/// | ---------- | ------------------------------------------------------------------------------------------------------------------------------- |
///
/// | Foreground | `onMessage` → Handle foreground messages, create & show notification                                                           |
///
/// | Background | `firebaseMessagingBackgroundHandler` → Handle background messages (data-only payloads) by creating & showing notification      |
///
/// | Background | `onMessageOpenedApp` → Handle app opened from background (user taps a notification)                                           |
///                                       if notification payload contains "notification" object                                                 |
///
/// | Terminated | `getNotificationAppLaunchDetails` → From main.dart in MyApp used to open notification dialog when app is in terminated state |
///
/// Notification body example for api:
///
/// Go to https://developers.google.com/oauthplayground to get OAuth 2.0 access token with "https://www.googleapis.com/auth/firebase.messaging" scope.
///
/// Then use the access token in the Authorization header of Postman.
///
/// Use URL: https://fcm.googleapis.com/v1/projects/tap-trust-and-pay-agent-app/messages:send
///
/// Without "notification" object, request body:
///
/// ```json
/// {
///    "message": {
///        "token": "xxx",
///        "data": {
///         "MESSAGE_TYPE": "PROMOTIONAL",
///         "title": "Notification Title",
///          "Content": "Notification Content",
///         "imageUrl": "https:xxx.png",
///         "datetime": "xxx"
///        }
///    }
/// }
/// ```
/// With "notification" object, request body:
///
/// ```json
/// {
///    "message": {
///        "token": "xxx",
///        "notification": {
///        "title": "Test Notification",
///        "body": "Notification Object Body",
///        "image": "https:xxx.png"
///        },
///        "data": {
///         "MESSAGE_TYPE": "PROMOTIONAL",
///         "title": "Notification Title",
///          "Content": "Notification Content",
///         "imageUrl": "https:xxx.png",
///         "datetime": "xxx"
///        }
///    }
/// }
/// ```
/// 
/// @author : Sayedul Haque Sarker, sezansarker@gmail.com
class FirebaseNotificationService {
  FirebaseNotificationService._();

  static final FirebaseNotificationService instance =
      FirebaseNotificationService._();

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  FlutterLocalNotificationsPlugin get localNotifications => _local;

  // IMPORTANT: Do NOT access FirebaseMessaging.instance before Firebase.initializeApp().
  late final FirebaseMessaging _messaging;

  final RxBool _isFirebaseInitialized = false.obs;
  bool get isFirebaseInitialized => _isFirebaseInitialized.value;

  final RxBool _isFlutterLocalNotificationsInitialized = false.obs;
  bool get isFlutterLocalNotificationsInitialized =>
      _isFlutterLocalNotificationsInitialized.value;

  final RxString _fcmToken = ''.obs;
  String get fcmToken => _fcmToken.value;

  Future<void> initNotifications() async {
    if (_isFirebaseInitialized.value &&
        _isFlutterLocalNotificationsInitialized.value) {
      return;
    }

    await _initLocal();
    await _initFirebase();
    await _subscribeToTopics();
  }

  /// Initialize flutter local notifications
  ///
  /// Can be called before or after Firebase is initialized; independent setup.
  Future<void> _initLocal() async {
    const androidInit = AndroidInitializationSettings("@mipmap/ic_launcher");

    const iosInit = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _local.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // it is responsible for when app is in foreground / background and user taps the notification
        // If in notification request body there is "data" payload, it will be in response.payload as JSON string
        // If in notification request body there is "notification" payload, it will not executed
        debugPrint(
          '🔔 onDidReceiveNotificationResponse response: \nPayload: ${response.payload}',
        );

        showNotificationDialog(
          notificationModel: FirebaseNotificationModel.fromMap(
            response.payload != null ? jsonDecode(response.payload!) : const {},
            null,
          ),
        );
      },
    );

    // Create notification channel for Android
    if (Platform.isAndroid) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        NotificationConstants.BASIC_CHANNEL_ID,
        NotificationConstants.BASIC_CHANNEL_NAME,
        description: NotificationConstants.BASIC_CHANNEL_DESCRIPTION,
        importance: Importance.max,
        playSound: true,
      );

      await _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    }

    _isFlutterLocalNotificationsInitialized.value = true;
  }

  /// Initialize Firebase and Firebase Messaging
  Future<void> _initFirebase() async {
    if (_isFirebaseInitialized.value) return;

    // Ensure Firebase is initialized before using any Firebase API
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Safe to access after initializeApp
    _messaging = FirebaseMessaging.instance;

    // Request notification permissions
    if (Platform.isIOS) {
      await _messaging.requestPermission();

      // Make notifications show while app is in foreground on iOS
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
    // Android 13+ may require POST_NOTIFICATIONS runtime permission.
    else if (Platform.isAndroid) {
      await _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }

    // Handle foreground messages then create and generate a notification
    FirebaseMessaging.onMessage.listen(_showNotification);

    /// Handle app opened from background (user taps a notification)
    /// if notification payload contains "notification" object
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      debugPrint('🔔 Notification opened from background: ${message.data}');

      // Small delay to ensure the app is ready
      await Future.delayed(const Duration(milliseconds: 500));

      await showNotificationDialog(
        notificationModel: FirebaseNotificationModel.fromMap(
          message.data,
          message.notification,
        ),
      );
    });

    await _getFCMToken();

    // Token refresh
    _messaging.onTokenRefresh.listen((token) {
      _fcmToken.value = token;
      debugPrint('FCM token refreshed: $token');
    });

    _isFirebaseInitialized.value = true;
  }

  /// Subscribe to default topics and test topics based on build mode
  Future<void> _subscribeToTopics() async {
    // Subscribe to default topics
    await subscribeToTopic(NotificationConstants.TOPIC_ADVERTISEMENT);
    await subscribeToTopic(NotificationConstants.TOPIC_UPDATE);

    if (kDebugMode) {
      // Subscribe to test topics in debug mode
      await subscribeToTopic(NotificationConstants.TEST_TOPIC_ADVERTISEMENT);
      await subscribeToTopic(NotificationConstants.TEST_TOPIC_UPDATE);
    } else {
      // Unsubscribe from test topics in release mode
      await unsubscribeFromTopic(
        NotificationConstants.TEST_TOPIC_ADVERTISEMENT,
      );
      await unsubscribeFromTopic(NotificationConstants.TEST_TOPIC_UPDATE);
    }
  }

  /// Get the current FCM token
  Future<void> _getFCMToken() async {
    try {
      String? token = await _messaging.getToken();
      if (token != null) {
        _fcmToken.value = token;
        debugPrint('FCM Token: $token');
      }
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
    }
  }

  /// Create and show a local notification from a RemoteMessage
  Future<void> _showNotification(RemoteMessage message) async {
    final RemoteNotification? notification = message.notification;
    final Map<String, dynamic> data = message.data;

    final notificationModel = FirebaseNotificationModel.fromMap(
      data,
      notification,
    );

    debugPrint(
      '🔔 Notification title: ${notificationModel.title} \n🔔 Notification body: ${notificationModel.body} \n🔔 Notification imageUrl: ${notificationModel.imageUrl} \n🔔 Notification Message Type: ${notificationModel.MESSAGE_TYPE} \n🔔 Notification datetime: ${notificationModel.datetime}',
    );

    final androidDetails = () async {
      if (notificationModel.imageUrl != null &&
          notificationModel.imageUrl!.isNotEmpty) {
        return await _showBigPictureNotification(
          notificationModel.title,
          notificationModel.body,
          notificationModel.imageUrl!,
          data,
        );
      } else if (notificationModel.body.length > 100) {
        return await _showBigTextNotification(
          notificationModel.title,
          notificationModel.body,
          data,
        );
      }

      return _showBasicNotification();
    }();

    final details = NotificationDetails(
      android: await androidDetails,
      iOS: const DarwinNotificationDetails(),
    );

    await _local.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: notificationModel.title,
      body: notificationModel.body,
      notificationDetails: details,
      payload: const JsonEncoder().convert(data),
    );
  }

  /// Basic notification style without any special formatting
  AndroidNotificationDetails _showBasicNotification() {
    return AndroidNotificationDetails(
      NotificationConstants.BASIC_CHANNEL_ID,
      NotificationConstants.BASIC_CHANNEL_NAME,
      channelDescription: NotificationConstants.BASIC_CHANNEL_DESCRIPTION,
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      playSound: true,
      enableVibration: true,
    );
  }

  /// Notification style with expanded text content
  Future<AndroidNotificationDetails> _showBigTextNotification(
    String title,
    String bigText,
    Map<String, dynamic> data,
  ) async {
    final BigTextStyleInformation bigTextStyleInformation =
        BigTextStyleInformation(
          bigText,
          htmlFormatBigText: true,
          contentTitle: title,
          htmlFormatContentTitle: true,
          summaryText: 'Expand for more',
          htmlFormatSummaryText: true,
        );

    return AndroidNotificationDetails(
      NotificationConstants.BASIC_CHANNEL_ID,
      NotificationConstants.BASIC_CHANNEL_NAME,
      channelDescription: NotificationConstants.BASIC_CHANNEL_DESCRIPTION,
      styleInformation: bigTextStyleInformation,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );
  }

  /// Notification style with big picture image
  Future<AndroidNotificationDetails> _showBigPictureNotification(
    String title,
    String summaryText,
    String imageUrl,
    Map<String, dynamic> data,
  ) async {
    final String? largeIconPath = await _downloadAndSaveImage(
      imageUrl,
      'bigPicture',
    );

    final AndroidBitmap<Object> bigPictureBitmap =
        (largeIconPath != null && largeIconPath.isNotEmpty)
        ? FilePathAndroidBitmap(largeIconPath)
        : const DrawableResourceAndroidBitmap('@mipmap/ic_launcher');

    final AndroidBitmap<Object> largeIconBitmap =
        (largeIconPath != null && largeIconPath.isNotEmpty)
        ? FilePathAndroidBitmap(largeIconPath)
        : const DrawableResourceAndroidBitmap('@mipmap/ic_launcher');

    final BigPictureStyleInformation bigPictureStyleInformation =
        BigPictureStyleInformation(
          bigPictureBitmap,
          largeIcon: largeIconBitmap,
          contentTitle: title,
          htmlFormatContentTitle: true,
          summaryText: summaryText,
          htmlFormatSummaryText: true,
        );

    return AndroidNotificationDetails(
      NotificationConstants.BASIC_CHANNEL_ID,
      NotificationConstants.BASIC_CHANNEL_NAME,
      channelDescription: NotificationConstants.BASIC_CHANNEL_DESCRIPTION,
      styleInformation: bigPictureStyleInformation,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );
  }

  /// Download image from URL and save to local file
  Future<String?> _downloadAndSaveImage(String url, String fileName) async {
    try {
      final Directory directory = await getApplicationDocumentsDirectory();
      final String filePath = '${directory.path}/$fileName';

      final http.Response response = await http.get(Uri.parse(url));
      final File file = File(filePath);

      await file.writeAsBytes(response.bodyBytes);
      return filePath;
    } catch (e) {
      debugPrint('Error downloading image: $e');
      return null;
    }
  }

  /// Subscribe to a Firebase Cloud Messaging topic
  Future<void> subscribeToTopic(String topic) async {
    if (!_isFirebaseInitialized.value) {
      await _initFirebase();
    }
    final String normalized = _normalizeTopic(topic);
    await _messaging.subscribeToTopic(normalized);
    debugPrint('Subscribed to topic: $normalized');
  }

  /// Unsubscribe from a Firebase Cloud Messaging topic
  Future<void> unsubscribeFromTopic(String topic) async {
    if (!_isFirebaseInitialized.value) {
      await _initFirebase();
    }
    final String normalized = _normalizeTopic(topic);
    await _messaging.unsubscribeFromTopic(normalized);
    debugPrint('Unsubscribed from topic: $normalized');
  }

  /// Delete the current Firebase Cloud Messaging token
  Future<void> deleteToken() async {
    await _messaging.deleteToken();
    _fcmToken.value = '';
    debugPrint('FCM token deleted');
  }

  /// Normalize a topic name for Firebase Cloud Messaging
  String _normalizeTopic(String topic) {
    // FCM topics should not contain "/topics/" prefix; enforce lowercase.
    final t = topic.trim();
    return t.replaceFirst(RegExp(r'^/topics/'), '').toLowerCase();
  }

  /// Show a dialog with the notification details when user taps a notification and app is in:
  /// - foreground or opened
  /// - from background/terminated state
  Future<void> showNotificationDialog({
    required FirebaseNotificationModel notificationModel,
  }) async {
    try {
      // Check if Get.context is available and app is fully initialized
      if (Get.context == null) {
        debugPrint('❌ Get.context is null, cannot show dialog');
        return;
      }

      // Ensure the dialog is not already showing
      if (Get.isDialogOpen == true) {
        debugPrint('❌ Dialog is already showing, cannot show another one');

        Get.back();
        await Future.delayed(const Duration(milliseconds: 300));
      }

      await Get.dialog(
        _buildNotificationDialog(Get.context!, notificationModel),
        barrierDismissible: true,
      );
    } catch (e) {
      debugPrint('❌ Error showing notification dialog: $e');

      // Fallback: Try again after a delay
      Future.delayed(const Duration(milliseconds: 1000), () async {
        if (Get.context != null) {
          await Get.dialog(
            _buildNotificationDialog(Get.context!, notificationModel),
            barrierDismissible: true,
          );
        }
      });
    }
  }

  Widget _buildNotificationDialog(
    BuildContext context,
    FirebaseNotificationModel notificationModel,
  ) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height * 0.90,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Close button
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  iconSize: 28,
                  color: PrimaryColor,
                  onPressed: () => Get.back(),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Image (optional)
                    if (notificationModel.imageUrl?.isNotEmpty == true) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          imageUrl: notificationModel.imageUrl!,
                          width: double.infinity,
                          height: MediaQuery.of(context).size.height * 0.30,
                          fit: BoxFit.contain,
                        ),
                      ),
                      SpaceVerticalMedium(),
                    ],

                    /// Date and time
                    if (notificationModel.datetime != null &&
                        notificationModel.datetime!.isNotEmpty) ...[
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          notificationModel.datetime!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: SubTextColor,
                          ),
                        ),
                      ),
                    ],

                    /// Title
                    Text(
                      notificationModel.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SpaceVerticalSmall(),

                    /// Body text
                    Text(
                      notificationModel.body,
                      style: const TextStyle(fontSize: 14),
                    ),
                    SpaceVerticalSmall(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
