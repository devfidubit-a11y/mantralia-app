import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/core/preferences.dart';
import 'package:mantralia/core/commitment.dart';
import 'package:mantralia/core/real_action.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  if (!const bool.fromEnvironment('REMINDERS_ONLY')) {
    testWidgets('First visit, personalization, guide, journal and relaunch', (
      tester,
    ) async {
      final storage = await SharedPreferences.getInstance();
      for (final key in [
        'welcomeSeen',
        'intention',
        'minutes',
        'moment',
        'journal',
        'engagement.v1',
      ]) {
        await storage.remove(key);
      }
      addTearDown(() async {
        for (final key in [
          'welcomeSeen',
          'intention',
          'minutes',
          'moment',
          'journal',
          'engagement.v1',
        ]) {
          await storage.remove(key);
        }
      });
      final preferences = Preferences(storage);
      await tester.pumpWidget(MantraliaApp(preferences: preferences));
      await tester.pumpAndSettle();

      Future<void> tap(String label) async {
        final finder = find.text(label).first;
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> shot(String name) async {
        debugPrint('QA: $name');
        await tester.runAsync(() async {
          for (final element in find.byType(Image).evaluate()) {
            final widget = element.widget as Image;
            await precacheImage(widget.image, element);
          }
          await Future<void>.delayed(const Duration(milliseconds: 400));
        });
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await binding.takeScreenshot(name);
      }

      await tester.pumpWidget(
        MantraliaApp(
          key: UniqueKey(),
          preferences: preferences,
          initialRoute: '/splash',
        ),
      );
      await shot('01-splash');
      await tester.pumpWidget(
        MantraliaApp(key: UniqueKey(), preferences: preferences),
      );
      await shot('02-welcome');
      await tap('Descubrir las prácticas');
      await shot('03-intencion');
      await tap('Conocer la manifestación');
      await shot('04-primera-practica');
      await tap('Omitir');
      expect(storage.getBool('welcomeSeen'), true);
      await shot('05-inicio');
      await tap('Perfil');
      await tap('Personalizar a mi ritmo');
      await tap('Personalizar en dos pasos');
      await tap('Recuperar enfoque');
      await shot('06-personalizar');
      await tap('Continuar');
      await tap('15');
      await tap('Al despertar');
      await shot('07-ritmo');
      await tap('Ver mi primera práctica');
      expect(storage.getInt('minutes'), 15);
      await shot('08-mi-plan');
      await tap('Entrar a Mantralia');
      await tap('Explorar');
      await tap('Meditaciones');
      await tap('Calmar mi mente');
      await tap('Comenzar mi práctica');
      await shot('09-guia');
      await tap('Terminé mi práctica');
      await tap('Me siento igual');
      await tester.enterText(
        find.byType(TextField),
        'Hoy elijo atender una sola cosa.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tap('Guardar en mi diario');
      for (var i = 0; i < 50 && find.text('Diario').evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tap('Diario');
      await shot('10-diario');
      expect(
        preferences.journal.single.note,
        'Hoy elijo atender una sola cosa.',
      );

      await storage.reload();
      final reloaded = Preferences(storage);
      await tester.pumpWidget(
        MantraliaApp(key: UniqueKey(), preferences: reloaded),
      );
      await tester.pumpAndSettle();
      expect(find.text('Haz espacio para\nlo que importa.'), findsOneWidget);
      expect(reloaded.journal.single.note, 'Hoy elijo atender una sola cosa.');
      expect(reloaded.intention, 'Recuperar enfoque');
      await shot('11-visita-recurrente');
      await tap('Explorar intención y propósito');
      await shot('12-proposito');
      await tap('Explorar mi intención');
      await tap('No estoy listo todavía');
      await shot('13-creencia');
      await tap('Continuar con mi elección');
      await tester.enterText(
        find.byType(TextField),
        'Hoy elijo aprender mientras avanzo.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await shot('14-intencion-metafisica');
      await tap('Hacer una pausa con mi intención');
      await shot('15-pausa-metafisica');
      await tap('Elegir mi siguiente paso');
      await tester.enterText(
        find.byType(TextField),
        'Escribir el primer párrafo de mi proyecto.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      Future<void> chooseMoment() async {
        await tester.ensureVisible(find.byKey(const ValueKey('choose-moment')));
        await tester.tap(find.byKey(const ValueKey('choose-moment')));
        await tester.pumpAndSettle();
        await tap('Aceptar');
        await tap('Aceptar');
      }

      await chooseMoment();
      await shot('16-compromiso');
      await tap('Guardar mi compromiso');
      expect(find.text('Compromiso guardado'), findsOneWidget);
      await shot('17-compromiso-guardado');
      await tap('Volver a mi día');
      await tap('Explorar');
      await tap('Ikigai');
      await shot('18-ikigai');
      await tap('Explorar lo que me mueve');
      await tester.enterText(
        find.byType(TextField).first,
        'Cocinar algo nuevo',
      );
      await tester.ensureVisible(find.byType(TextField).last);
      await tester.enterText(find.byType(TextField).last, 'Mi familia');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await shot('19-pistas-ikigai');
      await tap('Elegir una acción con sentido');
      await tester.enterText(
        find.byType(TextField),
        'Elegir una receta con mi familia.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await chooseMoment();
      await tap('Guardar mi compromiso');
      await tap('Volver a mi día');
      await tap('Diario');
      await shot('20-diario-compromisos');
      final finalState = Preferences(await SharedPreferences.getInstance());
      expect(finalState.journal.length, 3);
      expect(finalState.journal.first.commitment!.clues, [
        'Cocinar algo nuevo',
        '',
        'Mi familia',
      ]);
      expect(
        finalState.journal[1].commitment!.intention,
        'Hoy elijo aprender mientras avanzo.',
      );
      await tap('Ikigai · Mi compromiso');
      await shot('21-compromiso-detalle');
      await tester.pumpWidget(
        MantraliaApp(
          key: UniqueKey(),
          preferences: finalState,
          initialRoute: '/home',
        ),
      );
      await tester.pumpAndSettle();
      await shot('22-luma-hoy');
      await tap('Explorar');
      await shot('23-luma-explorar');
      await tap('Pasos cotidianos');
      await shot('24-luma-necesidad');
      await tap('Quiero empezar una tarea');
      await tester.enterText(
        find.byKey(const ValueKey('action-trigger')),
        'Después de mi café',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await shot('25-luma-plan');
      await tap('Elegir mi paso');
      expect(finalState.actions.active!.status, ActionStatus.selected);
      await tap('Empezar mi paso');
      await shot('26-luma-en-curso');
      await tap('¿Cómo me fue?');
      await tap('Avancé una parte');
      await tester.enterText(
        find.byKey(const ValueKey('action-reflection')),
        'Ya escribí el primer punto.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await shot('27-luma-avance-parcial');
      await tap('Guardar mi registro');
      expect(finalState.actions.active!.status, ActionStatus.partial);
      expect(finalState.actions.completedThisWeek(DateTime.now()), isEmpty);
      await tap('¿Cómo me fue?');
      await tap('Lo hice');
      await tap('Guardar mi registro');
      await shot('28-luma-reconocimiento');
      expect(finalState.actions.completedThisWeek(DateTime.now()).length, 1);
      expect(finalState.actions.sessions.length, 1);
      final reloadedActions = Preferences(
        await SharedPreferences.getInstance(),
      );
      expect(
        reloadedActions.actions.items.single.status,
        ActionStatus.completed,
      );
      expect(reloadedActions.journal.length, 3);
      await tester.pumpWidget(
        MantraliaApp(
          key: UniqueKey(),
          preferences: reloadedActions,
          initialRoute: '/progress',
        ),
      );
      await tester.pumpAndSettle();
      await shot('29-luma-progreso');
      await tap('Explorar');
      await tap('Explorar experiencias');
      await shot('30-luma-programa');
      await tester.pumpWidget(
        MantraliaApp(
          key: UniqueKey(),
          preferences: reloadedActions,
          initialRoute: '/diary',
        ),
      );
      await tester.pumpAndSettle();
      await shot('31-luma-diario');
    });
  }

  testWidgets(
    'Native reminder is registered and cancelled with its journal record',
    (tester) async {
      final prefs = Preferences(await SharedPreferences.getInstance());
      JournalEntry? entry;
      addTearDown(() async {
        if (entry != null && prefs.journal.any((e) => e.id == entry!.id)) {
          await prefs.deleteEntry(entry);
        }
      });
      entry = await prefs.savePurpose(
        PurposeCommitment(
          path: PurposePath.ikigai,
          action: 'Comprobación del recordatorio en iOS.',
          when: DateTime.now().add(const Duration(minutes: 5)),
          clues: const ['Una prueba real del sistema', '', ''],
        ),
        remind: true,
      );
      final id = entry.commitment!.reminderId!;
      final pending = await FlutterLocalNotificationsPlugin()
          .pendingNotificationRequests();
      debugPrint(
        'QA reminder platform=$defaultTargetPlatform now=${DateTime.now()} when=${entry.commitment!.when} id=$id pending=${pending.map((n) => '${n.id}:${n.payload}').toList()}',
      );
      expect(pending.any((n) => n.id == id && n.payload == '/diary'), isTrue);
      await prefs.deleteEntry(entry);
      expect(
        (await FlutterLocalNotificationsPlugin().pendingNotificationRequests())
            .any((n) => n.id == id),
        isFalse,
      );
    },
  );
}
