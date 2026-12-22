import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as data;
import 'package:timezone/timezone.dart' as tz;

const firstWishId = 20000;

int? mirrorHourFromPayload(String? payload) {
  if (payload == null || !payload.startsWith('mirror:')) return null;
  final hour = int.tryParse(payload.substring(7));
  return hour != null && hour >= 0 && hour < 24 ? hour : null;
}

tz.TZDateTime nextMirrorTime(tz.TZDateTime now, int hour) {
  tz.TZDateTime at(int day) =>
      tz.TZDateTime(now.location, now.year, now.month, day, hour, hour);
  // A spring-forward gap can normalize 02:02 to 03:02. Do not repeat that
  // normalized time for the rest of the year.
  for (var day = now.day; day <= now.day + 2; day++) {
    final candidate = at(day);
    if (candidate.hour == hour &&
        candidate.minute == hour &&
        candidate.isAfter(now)) {
      return candidate;
    }
  }
  throw StateError('Hora local no disponible.');
}

class LocalReminders {
  LocalReminders(this.onOpen, {this.onWish});

  final ValueChanged<int>? onWish;

  final ValueChanged<int> onOpen;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;
  // Reserved for the two daily pauses. Never cancel other scheduled routines.
  static const _slots = [11001, 11002];

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  void _open(NotificationResponse? response) {
    final payload = response?.payload;
    if (payload != null && payload.startsWith('wish:')) {
      final id = int.tryParse(payload.substring(5));
      if (id != null && id >= firstWishId && id <= 0x7fffffff) onWish?.call(id);
      return;
    }
    final hour = mirrorHourFromPayload(payload);
    if (hour != null) onOpen(hour);
  }

  Future<void> initialize() => _ready ??= _initialize();

  Future<void> _initialize() async {
    try {
      final ok = await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: _open,
      );
      if (ok != true) throw StateError('No se pudieron iniciar los avisos.');
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true) {
        _open(launch?.notificationResponse);
      }
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }

  Future<bool> permitted({bool request = false}) async {
    await initialize();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()!;
      if (request) {
        await ios.requestPermissions(alert: true, sound: true, badge: false);
      }
      final status = await ios.checkPermissions();
      return status?.isEnabled == true && status?.isAlertEnabled == true;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()!;
    if (request) await android.requestNotificationsPermission();
    return await android.areNotificationsEnabled() == true;
  }

  Future<bool> openSettings() async =>
      await _plugin.openAppNotificationSettings() == true;

  Future<tz.Location> _location() async {
    data.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    return tz.getLocation(zone.identifier);
  }

  Future<void> scheduleWish(int id, DateTime when) async {
    await initialize();
    if (id < firstWishId) throw ArgumentError.value(id);
    await _plugin.zonedSchedule(
      id: id,
      title: 'Tu próximo paso',
      body: 'Vuelve a Mantralia para retomar tu compromiso.',
      scheduledDate: tz.TZDateTime.from(when, await _location()),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'wish:$id',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('wishes', 'Peticiones'),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> cancelWish(int id) async {
    if (id < firstWishId) throw ArgumentError.value(id);
    await initialize();
    await _plugin.cancel(id: id);
  }

  Future<void> replace(List<int> hours, {required bool sound}) async {
    await initialize();
    if (hours.length > _slots.length || hours.any((h) => h < 0 || h > 23)) {
      throw ArgumentError.value(hours);
    }
    if (hours.isNotEmpty) {
      final now = tz.TZDateTime.now(await _location());
      for (final (i, hour) in hours.indexed) {
        final hh = hour.toString().padLeft(2, '0');
        await _plugin.zonedSchedule(
          id: _slots[i],
          title: '$hh:$hh · Hora espejo',
          body: 'Tómate tres minutos para hacer una pausa.',
          scheduledDate: nextMirrorTime(now, hour),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: 'mirror:$hour',
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              sound ? 'mirror_daily' : 'mirror_quiet',
              sound ? 'Horas espejo' : 'Horas espejo en silencio',
              playSound: sound,
              enableVibration: sound,
            ),
            iOS: DarwinNotificationDetails(presentSound: sound),
          ),
        );
      }
    }
    for (final id in _slots.skip(hours.length)) {
      await _plugin.cancel(id: id);
    }
  }
}
