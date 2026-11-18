import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/task.dart';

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

  Future<bool> canScheduleExactNotifications() async {
    final allowed = await _android?.canScheduleExactNotifications();
    return allowed ?? true;
  }

  DateTime? reminderAt(Task task) {
    final dueAt = task.dueAt;
    final minutes = task.reminderMinutes;
    if (dueAt == null || minutes == null || minutes <= 0) return null;
    return dueAt.subtract(Duration(minutes: minutes));
  }

  bool isReminderMissed(Task task) {
    final at = reminderAt(task);
    return at != null && !at.isAfter(DateTime.now());
  }

  Future<void> schedule(Task task) async {
    await init();
    await cancel(task);

    final dueAt = task.dueAt;
    if (task.isHatched || dueAt == null) return;

    final reminder = reminderAt(task);
    if (reminder != null) {
      await _scheduleAt(
        id: task.notifId,
        at: reminder,
        title: 'Telur hampir menetas',
        body:
            '"${task.title}" tinggal ${task.reminderMinutes} menit lagi. Ayo dierami!',
        payload: task.id,
      );
    }

    await _scheduleAt(
      id: task.notifId + 1,
      at: dueAt,
      title: 'Waktunya menetas',
      body:
          'Telur "${task.title}" sudah sampai deadline. Tetaskan sebelum busuk!',
      payload: task.id,
    );
  }

  Future<void> cancel(Task task) async {
    await init();
    await Future.wait([
      _plugin.cancel(id: task.notifId),
      _plugin.cancel(id: task.notifId + 1),
      _plugin.cancel(id: task.notifId + 2),
    ]);
  }

  Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAll();
  }

  Future<void> rescheduleAll(Iterable<Task> tasks) async {
    await init();
    try {
      await _plugin.cancelAllPendingNotifications();
    } catch (_) {}
    for (final task in tasks) {
      try {
        await schedule(task);
      } catch (_) {}
    }
  }

  Future<void> showTestNotification() async {
    await _plugin.show(
      id: _testNotificationId,
      title: 'Tes notifikasi',
      body: 'Kandang siap. Pengingat telur akan muncul di sini.',
      notificationDetails: _details,
    );
  }

  Future<void> _scheduleAt({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    required String payload,
  }) async {
    if (!at.isAfter(DateTime.now())) return;

    final scheduledDate = tz.TZDateTime.from(at, tz.local);
    final mode = await canScheduleExactNotifications()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    try {
      await _zonedSchedule(
        id: id,
        scheduledDate: scheduledDate,
        title: title,
        body: body,
        payload: payload,
        mode: mode,
      );
    } on PlatformException catch (e) {
      if (e.code != 'exact_alarms_not_permitted') rethrow;
      await _zonedSchedule(
        id: id,
        scheduledDate: scheduledDate,
        title: title,
        body: body,
        payload: payload,
        mode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> _zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required String title,
    required String body,
    required String payload,
    required AndroidScheduleMode mode,
  }) {
    return _plugin.zonedSchedule(
      id: id,
      scheduledDate: scheduledDate,
      notificationDetails: _details,
      androidScheduleMode: mode,
      title: title,
      body: body,
      payload: payload,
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
