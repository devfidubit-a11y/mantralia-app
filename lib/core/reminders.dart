import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as tz;

abstract interface class ReminderScheduler {
  Future<bool> requestPermission();
  Future<void> schedule(int id, DateTime when);
  Future<void> cancel(int id);
}

class LocalReminders implements ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _initializing;

  Future<void> _initialize() => _initializing ??= _setup();

  Future<void> _setup() async {
    if (kIsWeb ||
        ![
          TargetPlatform.iOS,
          TargetPlatform.android,
        ].contains(defaultTargetPlatform)) {
      throw UnsupportedError('Los recordatorios requieren iOS o Android.');
    }
    try {
      timezone_data.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
    } catch (_) {
      _initializing = null;
      rethrow;
    }
  }

  @override
  Future<bool> requestPermission() async {
    await _initialize();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true, badge: false) ??
          false;
    }
    return await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        false;
  }

  @override
  Future<void> schedule(int id, DateTime when) async {
    if (!when.isAfter(DateTime.now())) {
      throw StateError('Elige una fecha futura.');
    }
    await _initialize();
    await _plugin.zonedSchedule(
      id: id,
      title: 'Un paso para lo que importa',
      body: 'Tu compromiso te espera en el diario de Mantralia.',
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'commitments',
          'Mis compromisos',
          channelDescription:
              'Recordatorios que eliges para tus próximos pasos.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: '/diary',
    );
  }

  @override
  Future<void> cancel(int id) async {
    await _initialize();
    await _plugin.cancel(id: id);
  }
}
