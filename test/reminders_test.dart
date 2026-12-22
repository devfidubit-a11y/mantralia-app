import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/core/preferences.dart';
import 'package:mantralia/core/reminders.dart';
import 'package:mantralia/main.dart';
import 'package:mantralia/core/wishes.dart';
import 'package:mantralia/features/routines.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as data;
import 'package:timezone/timezone.dart' as tz;

import 'app_test.dart' show tapVisible;

const notifications = MethodChannel(
  'dexterous.com/flutter/local_notifications',
);
const timezone = MethodChannel('flutter_timezone');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];
  final scheduled = <int, Map>{};
  bool allowed = false;
  int? failOn;
  String? launch;

  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/fonts/Manrope-400.ttf'))).load();
  });

  setUp(() {
    calls.clear();
    scheduled.clear();
    allowed = false;
    failOn = null;
    launch = null;
    SharedPreferences.setMockInitialValues({});
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(
      timezone,
      (call) async => 'Europe/Madrid',
    );
    messenger.setMockMethodCallHandler(notifications, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'initialize':
        case 'openAppNotificationSettings':
          return true;
        case 'getNotificationAppLaunchDetails':
          return launch == null
              ? null
              : {
                  'notificationLaunchedApp': true,
                  'notificationResponse': {
                    'notificationResponseType': 0,
                    'payload': launch,
                  },
                };
        case 'checkPermissions':
          return {'isEnabled': allowed, 'isAlertEnabled': allowed};
        case 'requestPermissions':
        case 'requestNotificationsPermission':
        case 'areNotificationsEnabled':
          return allowed;
        case 'zonedSchedule':
          final args = call.arguments as Map;
          if (failOn == args['id']) {
            failOn = null;
            throw PlatformException(code: 'schedule_failed');
          }
          scheduled[args['id'] as int] = args;
          return null;
        case 'cancel':
          final args = call.arguments;
          scheduled.remove(args is int ? args : args['id']);
          return null;
        default:
          throw UnsupportedError(call.method);
      }
    });
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(timezone, null);
    messenger.setMockMethodCallHandler(notifications, null);
  });

  Future<Preferences> showSettings(WidgetTester t) async {
    final p = Preferences(
      await SharedPreferences.getInstance(),
      reminders: LocalReminders((_) {}),
    );
    await t.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/mirror/reminders'),
    );
    await t.pumpAndSettle();
    return p;
  }

  Future<void> tap(WidgetTester t, String label) =>
      tapVisible(t, find.text(label).last);
  test('Próxima pausa elige la más cercana incluso después de medianoche', () {
    expect(nextPause(DateTime(2026, 12, 31, 10, 53), [22, 11]), (
      hour: 11,
      minutes: 18,
    ));
    expect(nextPause(DateTime(2026, 12, 31, 23, 52), [11, 7]), (
      hour: 7,
      minutes: 435,
    ));
    expect(nextPause(DateTime(2026, 12, 31, 23, 59), []), (
      hour: 0,
      minutes: 1,
    ));
  });

  testWidgets('La portada de Horas espejo abre el atajo guardado', (t) async {
    SharedPreferences.setMockInitialValues({
      'journey': '{"mirror_reminders":[17]}',
    });
    final p = Preferences(await SharedPreferences.getInstance());
    await t.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/mirror'));
    await t.pumpAndSettle();
    await tap(t, '17:17');
    expect(find.text('¿Qué deseas hoy?'), findsOneWidget);
    expect(find.text('17:17'), findsOneWidget);
  });
  test('La siguiente hora es local incluso al cambiar de día y de horario', () {
    data.initializeTimeZones();
    final zone = tz.getLocation('Europe/Madrid');
    expect(
      nextMirrorTime(tz.TZDateTime(zone, 2026, 3, 28, 22), 7),
      tz.TZDateTime(zone, 2026, 3, 29, 7, 7),
    );
    expect(
      nextMirrorTime(tz.TZDateTime(zone, 2026, 12, 31, 11, 11), 11),
      tz.TZDateTime(zone, 2027, 1, 1, 11, 11),
    );
    expect(
      nextMirrorTime(tz.TZDateTime(zone, 2026, 12, 31, 11, 10), 11),
      tz.TZDateTime(zone, 2026, 12, 31, 11, 11),
    );
    expect(
      nextMirrorTime(tz.TZDateTime(zone, 2026, 3, 29, 0), 2),
      tz.TZDateTime(zone, 2026, 3, 30, 2, 2),
    );
    for (final payload in ['mirror:-1', 'mirror:24', '/home', null]) {
      expect(mirrorHourFromPayload(payload), isNull);
    }
  });
  testWidgets(
    'Android programa avisos diarios en silencio y cancela solo sus dos horarios',
    (t) async {
      final p = await showSettings(t);
      expect(calls, isEmpty);
      allowed = true;
      await tap(t, 'Avisos diarios');
      await tap(t, '07:07');
      await tapVisible(t, find.widgetWithText(FilterChip, '22:22'));
      await tap(t, 'Sonido del aviso');
      await tap(t, 'Guardar preferencias');
      expect(find.text('Avisos diarios programados.'), findsOneWidget);
      expect(scheduled.values.map((m) => m['payload']), [
        'mirror:7',
        'mirror:22',
      ]);
      for (final m in scheduled.values) {
        expect(m['platformSpecifics']['playSound'], isFalse);
        expect(m['matchDateTimeComponents'], DateTimeComponents.time.index);
        expect(m['timeZoneName'], 'Europe/Madrid');
      }
      expect(scheduled.values.first['scheduledDateTime'], contains('07:07:00'));
      expect(p.mirrorEnabled, isTrue);
      await tap(t, 'Elegir mis horas');
      await tap(t, 'Horas de aviso');
      await tapVisible(t, find.widgetWithText(FilterChip, '22:22'));
      await tap(t, 'Guardar preferencias');
      expect(scheduled.values.single['payload'], 'mirror:7');
      await tap(t, 'Elegir mis horas');
      await tap(t, 'Seguir sin avisos');
      expect(scheduled, isEmpty);
      expect(p.mirrorEnabled, isFalse);
      expect(p.mirrorShortcuts, [7]);
      expect(calls.any((c) => c.method == 'cancelAll'), isFalse);
    },
  );
  testWidgets(
    'Permiso bloqueado conserva los atajos y al volver de Ajustes vuelve a comprobarlo',
    (t) async {
      final p = await showSettings(t);
      await tap(t, 'Avisos diarios');
      await tap(t, '11:11');
      await tap(t, 'Guardar preferencias');
      expect(find.text('Los avisos están bloqueados.'), findsOneWidget);
      expect(p.mirrorShortcuts, [11]);
      expect(p.mirrorEnabled, isFalse);
      expect(scheduled, isEmpty);
      await tap(t, 'Abrir Ajustes del teléfono');
      expect(calls.last.method, 'openAppNotificationSettings');
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      allowed = true;
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(
        calls.where((c) => c.method == 'requestNotificationsPermission'),
        hasLength(1),
      );
      expect(scheduled.values.single['payload'], 'mirror:11');
      expect(p.mirrorEnabled, isTrue);
    },
  );
  testWidgets(
    'El descanso descarta horas nocturnas y no pide permiso sin horas',
    (t) async {
      await showSettings(t);
      await tap(t, 'Avisos diarios');
      await tap(t, 'Descanso nocturno');
      await tap(t, '00:00');
      await tap(t, 'Descanso nocturno');
      expect(find.text('00:00'), findsNothing);
      await tap(t, 'Guardar preferencias');
      expect(
        find.text('Elige una hora para activar los avisos.'),
        findsOneWidget,
      );
      expect(calls, isEmpty);
    },
  );
  testWidgets(
    'Al abrir la notificación se carga el mandala elegido sin pedir permiso',
    (t) async {
      launch = 'mirror:19';
      await t.pumpWidget(const Bootstrap());
      await t.pumpAndSettle();
      expect(find.text('19:19'), findsOneWidget);
      expect(find.text('¿Qué deseas hoy?'), findsOneWidget);
      expect(
        calls.any((c) => c.method == 'requestNotificationsPermission'),
        isFalse,
      );
    },
  );
  testWidgets('Un aviso con la app abierta lleva a la hora indicada', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({'onboardingDone': true});
    await t.pumpWidget(const Bootstrap());
    await t.pumpAndSettle();
    await messenger.handlePlatformMessage(
      notifications.name,
      notifications.codec.encodeMethodCall(
        const MethodCall('didReceiveNotificationResponse', {
          'notificationResponseType': 0,
          'payload': 'mirror:17',
        }),
      ),
      null,
    );
    await t.pumpAndSettle();
    expect(find.text('17:17'), findsOneWidget);
    expect(find.text('¿Qué deseas hoy?'), findsOneWidget);
  });

  testWidgets('Los atajos anteriores no activan avisos al migrar', (t) async {
    SharedPreferences.setMockInitialValues({
      'journey': '{"mirror_reminders":[8,12]}',
    });
    final p = await showSettings(t);
    await tap(t, 'Guardar preferencias');
    expect(calls, isEmpty);
    expect(p.mirrorEnabled, isFalse);
    expect(p.mirrorShortcuts, [8, 12]);
    expect(find.text('Tus atajos están listos.'), findsOneWidget);
  });

  testWidgets('Avisos bloqueados en pantalla pequeña y con texto al doble', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final p = await showSettings(t);
    await tap(t, 'Avisos diarios');
    await tap(t, '07:07');
    await tap(t, 'Guardar preferencias');
    expect(find.text('Los avisos están bloqueados.'), findsOneWidget);
    await tap(t, 'Seguir sin avisos');
    expect(p.mirrorShortcuts, [7]);
    expect(scheduled, isEmpty);
  });
  test(
    'iOS no solicita permisos al arrancar y programa solo tras aceptar',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      IOSFlutterLocalNotificationsPlugin.registerWith();
      final service = LocalReminders((_) {});
      await service.initialize();
      expect(calls.first.arguments['requestAlertPermission'], isFalse);
      expect(await service.permitted(), isFalse);
      allowed = true;
      expect(await service.permitted(request: true), isTrue);
      await service.replace([12], sound: false);
      expect(scheduled.values.single['payload'], 'mirror:12');
      expect(
        scheduled.values.single['platformSpecifics']['presentSound'],
        isFalse,
      );
      await service.replace([], sound: false);
      expect(scheduled, isEmpty);
    },
  );
  test('Un fallo en el segundo aviso restaura el horario anterior', () async {
    final p = Preferences(
      await SharedPreferences.getInstance(),
      reminders: LocalReminders((_) {}),
    );
    Future<void> set(List<int> hours) => p.saveMirrorSettings(
      hours,
      enabled: true,
      sound: true,
      quietNight: true,
    );
    await set([9]);
    failOn = 11002;
    await expectLater(set([7, 11]), throwsA(isA<PlatformException>()));
    expect(scheduled.values.single['payload'], 'mirror:9');
    expect(p.mirrorShortcuts, [9]);
  });
  Future<Preferences> newCommitment(WidgetTester t) async {
    final p = Preferences(
      await SharedPreferences.getInstance(),
      reminders: LocalReminders((_) {}),
    );
    await t.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/wishes/map'),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Un proyecto privado');
    await tap(t, 'Revisar mi petición');
    await tap(t, 'Empezar el ritual');
    await tap(t, 'Elegir mi próximo paso');
    await t.enterText(find.byType(TextField), 'Escribir mi propuesta');
    await t.pumpAndSettle();
    await tap(t, 'Añadir un recordatorio');
    await tap(t, 'Elegir hora');
    return p;
  }

  test('La próxima hora elegida pasa a mañana si ya ha transcurrido', () {
    final now = DateTime(2026, 12, 31, 14, 30, 25);
    expect(nextCommitment(now, 14, 31), DateTime(2026, 12, 31, 14, 31));
    expect(nextCommitment(now, 14, 30), DateTime(2027, 1, 1, 14, 30));
    expect(nextCommitment(now, 8, 0), DateTime(2027, 1, 1, 8));
  });

  testWidgets(
    'Peticiones con texto al doble permite volver de la guía y guardar',
    (t) async {
      final p = await newCommitment(t);
      t.view.physicalSize = const Size(320, 568);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await tap(t, 'Empezar una tarea');
      await tap(t, 'Volver a mi paso');
      await tap(t, 'Guardar sin recordatorio');
      expect(p.wishes.single['step'], 'Escribir mi propuesta');
      expect(scheduled, isEmpty);
    },
  );

  test(
    'iOS mantiene el aviso de una petición al apagar Horas espejo',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      IOSFlutterLocalNotificationsPlugin.registerWith();
      final service = LocalReminders((_) {});
      allowed = true;
      expect(await service.permitted(request: true), isTrue);
      await service.scheduleWish(
        firstWishId,
        DateTime.now().add(const Duration(hours: 1)),
      );
      await service.replace([], sound: false);
      expect(scheduled.values.single['payload'], 'wish:$firstWishId');
      await service.cancelWish(firstWishId);
      expect(scheduled, isEmpty);
    },
  );

  testWidgets(
    'Peticiones programa un solo aviso privado y permite cancelarlo desde el diario',
    (t) async {
      allowed = true;
      final p = await newCommitment(t);
      await p.reminders!.replace([11], sound: true);
      await tap(t, 'Guardar petición y paso');
      expect(p.wishes, hasLength(1));
      final id = p.wishes.first['id'] as int;
      final notice = scheduled[id]!;
      expect(notice['payload'], 'wish:$id');
      expect(notice['matchDateTimeComponents'], isNull);
      expect(notice.toString(), isNot(contains('proyecto privado')));
      expect(notice.toString(), isNot(contains('mi propuesta')));
      expect(reminderDate(p.wishes.single)!.isAfter(DateTime.now()), isTrue);
      await t.pumpWidget(
        MantraliaApp(
          key: const ValueKey('journal'),
          preferences: p,
          initialRoute: '/reflections',
        ),
      );
      await t.pumpAndSettle();
      await tapVisible(t, find.textContaining('Escribir mi propuesta'));
      await tap(t, 'Quitar recordatorio');
      expect(reminderDate(p.wishes.single), isNull);
      expect(scheduled.values.single['payload'], 'mirror:11');
      await tap(t, 'Empezar mi paso');
      expect(find.text('Escribir mi propuesta'), findsOneWidget);
    },
  );

  testWidgets(
    'Peticiones conserva el borrador sin permiso y admite guardarlo sin avisos',
    (t) async {
      final p = await newCommitment(t);
      await tap(t, 'Guardar petición y paso');
      expect(find.text('Abrir Ajustes del teléfono'), findsOneWidget);
      expect(p.wishes, isEmpty);
      await tap(t, 'Abrir Ajustes del teléfono');
      expect(calls.last.method, 'openAppNotificationSettings');
      await tap(t, 'Guardar sin recordatorio');
      expect(p.wishes.single['step'], 'Escribir mi propuesta');
      expect(reminderDate(p.wishes.single), isNull);
      expect(scheduled, isEmpty);
    },
  );

  testWidgets(
    'Un fallo al programar permite reintentar sin duplicar la petición',
    (t) async {
      allowed = true;
      final p = await newCommitment(t);
      failOn = firstWishId;
      await tap(t, 'Guardar petición y paso');
      expect(find.textContaining('No se pudo guardar'), findsOneWidget);
      expect(p.wishes, isEmpty);
      await tap(t, 'Guardar petición y paso');
      expect(p.wishes, hasLength(1));
      expect(scheduled.length, 1);
    },
  );

  testWidgets(
    'El aviso abre la petición elegida aunque exista otra más reciente',
    (t) async {
      final p = Preferences(await SharedPreferences.getInstance());
      await p.addWish(
        topic: 'Trabajo',
        wish: 'Mi proyecto',
        step: 'Abrir el documento',
      );
      await p.addWish(topic: 'Casa', wish: 'Orden', step: 'Hacer la cama');
      launch = 'wish:${p.wishes.last['id']}';
      await t.pumpWidget(const Bootstrap());
      await t.pumpAndSettle();
      expect(find.text('Abrir el documento'), findsOneWidget);
      expect(find.text('Hacer la cama'), findsNothing);
      expect(find.text('Tu compromiso'), findsOneWidget);
    },
  );

  testWidgets(
    'Sin servicio nativo, el aviso aparece en la app y abre el paso correcto',
    (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      SharedPreferences.setMockInitialValues({'onboardingDone': true});
      final p = Preferences(await SharedPreferences.getInstance());
      await p.addWish(
        topic: 'Casa',
        wish: 'Luz',
        step: 'Abrir la ventana',
        when: DateTime.now().add(const Duration(minutes: 2)),
      );
      await t.pumpWidget(const Bootstrap());
      await t.pumpAndSettle();
      await t.pump(const Duration(minutes: 3));
      await t.pumpAndSettle();
      await tap(t, 'Ver mi paso');
      expect(find.text('Abrir la ventana'), findsOneWidget);
      expect(calls, isEmpty);
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets(
    'Cancelar desde el navegador retira el temporizador de la sesión',
    (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      SharedPreferences.setMockInitialValues({'onboardingDone': true});
      final p = Preferences(await SharedPreferences.getInstance());
      await p.addWish(
        topic: 'Mesa',
        wish: 'Orden',
        step: 'Ordenar',
        when: DateTime.now().add(const Duration(minutes: 2)),
      );
      await t.pumpWidget(const Bootstrap());
      await t.pumpAndSettle();
      final app = t.widget<MantraliaApp>(find.byType(MantraliaApp));
      await app.preferences.cancelWishReminder(firstWishId);
      await t.pump(const Duration(minutes: 3));
      await t.pumpAndSettle();
      expect(find.text('Ver mi paso'), findsNothing);
      debugDefaultTargetPlatformOverride = null;
    },
  );
}
