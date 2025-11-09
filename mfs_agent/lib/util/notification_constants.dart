class NotificationConstants {
  NotificationConstants._();

  static final NotificationConstants instance = NotificationConstants._();

  static const String BASIC_CHANNEL_ID = 'basic_channel';
  static const String BASIC_CHANNEL_NAME = 'Basic Notifications';
  static const String BASIC_CHANNEL_DESCRIPTION =
      'This channel is for basic notification';

  static const String HIGH_IMPORTANCE_CHANNEL_ID = 'high_importance_channel';
  static const String HIGH_IMPORTANCE_CHANNEL_NAME =
      'High Importance Notifications';
  static const String HIGH_IMPORTANCE_CHANNEL_DESCRIPTION =
      'This channel is used for important notifications.';

  static const String TOPIC_ADVERTISEMENT = 'advertisement';
  static const String TOPIC_UPDATE = 'update';

  static const String TEST_TOPIC_ADVERTISEMENT = 'test_advertisement';
  static const String TEST_TOPIC_UPDATE = 'test_update';
}
