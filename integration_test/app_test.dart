import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/core/preferences.dart';
import 'package:mantralia/core/reminders.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  if (!const bool.fromEnvironment('REMINDERS_ONLY')) {
    testWidgets('La bienvenida abre la personalización y vuelve al inicio', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = Preferences(
        await SharedPreferences.getInstance(),
        withDefaultAlarm: false,
      );

      Future<void> open(String route) async {
        await tester.pumpWidget(
          MantraliaApp(
            key: ValueKey(route),
            preferences: preferences,
            initialRoute: route,
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> tap(String label) async {
        final item = find.text(label).hitTestable().last;
        await tester.ensureVisible(item);
        await tester.tap(item);
        await tester.pumpAndSettle();
      }

      await open('/welcome');
      await tap('Preparar mi práctica');
      expect(find.text('¿Cómo llegas hoy?'), findsOneWidget);
      await tap('Empezar');
      expect(find.text('ÚLTIMOS 7 DÍAS'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('¿Cómo llegas hoy?'), findsOneWidget);

      await open('/home');
      await tap('Prácticas');
      expect(find.text('Rituales'), findsOneWidget);
      await tap('Señales');
      expect(find.text('Astrología'), findsOneWidget);
      await tap('Perfil');
      expect(find.text('Cuenta y preferencias'), findsOneWidget);
    });
  }

  testWidgets('El sistema registra y cancela un aviso de intención', (
    tester,
  ) async {
    final reminders = LocalReminders((_) {});
    final plugin = FlutterLocalNotificationsPlugin();
    const id = 0x7fff0001;

    addTearDown(() => reminders.cancelWish(id));
    await reminders.scheduleWish(
      id,
      DateTime.now().add(const Duration(minutes: 5)),
    );
    final pending = await plugin.pendingNotificationRequests();
    expect(
      pending.any((item) => item.id == id && item.payload == 'wish:$id'),
      isTrue,
    );

    await reminders.cancelWish(id);
    expect(
      (await plugin.pendingNotificationRequests()).any((item) => item.id == id),
      isFalse,
    );
  }, skip: kIsWeb || !LocalReminders.supported);
}
