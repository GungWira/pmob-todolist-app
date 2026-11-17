import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const channelId = 'pengingat_telur';
  static const channelName = 'Pengingat Telur';
  static const channelDescription = 'Pengingat dan batas waktu telur';
  static const _testNotificationId = 999999;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    final timezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(_resolveLocation(timezone.identifier));

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
    );

    await _android?.createNotificationChannel(
      const AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDescription,
        importance: Importance.high,
      ),
    );

    _initialized = true;
  }

  tz.Location _resolveLocation(String identifier) {
    for (final name in [identifier, 'Etc/$identifier']) {
      try {
        return tz.getLocation(name);
      } on tz.LocationNotFoundException {
        continue;
      }
    }
    return tz.getLocation('Etc/UTC');
  }

  Future<bool> requestPermission() async {
    final granted = await _android?.requestNotificationsPermission();
    return granted ?? true;
  }

  Future<void> showTestNotification() async {
    await _plugin.show(
      id: _testNotificationId,
      title: 'Tes notifikasi',
      body: 'Kandang siap. Pengingat telur akan muncul di sini.',
      notificationDetails: _details,
    );
  }

  NotificationDetails get _details => const NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    ),
  );
}
