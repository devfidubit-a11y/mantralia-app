import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/core/commitment.dart';
import 'package:mantralia/core/preferences.dart';
import 'package:mantralia/core/reminders.dart';
import 'package:mantralia/features/purpose.dart';
import 'package:mantralia/core/design.dart';

class RejectingStore extends InMemorySharedPreferencesStore {
  RejectingStore() : super.empty();
  bool reject = false;
  @override
  Future<bool> setValue(String valueType, String key, Object value) async =>
      reject ? false : super.setValue(valueType, key, value);
}

class FakeReminders implements ReminderScheduler {
  bool allowed = true;
  bool failSchedule = false;
  int permissionRequests = 0;
  final scheduled = <int, DateTime>{};
  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allowed;
  }

  @override
  Future<void> schedule(int id, DateTime when) async {
    if (failSchedule) throw StateError('El recordatorio no se pudo programar.');
    scheduled[id] = when;
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
  }
}

class FailingPreferences extends Preferences {
  FailingPreferences(super.storage, {super.reminders});
  bool fail = true;
  @override
  Future<void> saveEntry(JournalEntry entry) async {
    if (fail) throw StateError('No pudimos guardar el compromiso.');
    return super.saveEntry(entry);
  }
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> chooseMoment(WidgetTester tester) async {
  await tap(tester, find.byKey(const ValueKey('choose-moment')));
  await tap(tester, find.text('Aceptar'));
  await tap(tester, find.text('Aceptar'));
}

PurposeCommitment reflection({DateTime? when}) => PurposeCommitment(
  path: PurposePath.ikigai,
  action: 'Preparar una cena para mi familia.',
  when: when ?? DateTime.now().add(const Duration(days: 1)),
  clues: const ['Cocinar', '', 'Mi familia'],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences storage;
  late FakeReminders reminders;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = await SharedPreferences.getInstance();
    reminders = FakeReminders();
  });

  test('Both reflections round-trip; editing replaces one record; deleting cancels reminder', () async {
    final prefs = Preferences(storage, reminders: reminders);
    final entry = await prefs.savePurpose(reflection(), remind: true);
    expect(reminders.scheduled.length, 1);
    final loaded = Preferences(storage, reminders: reminders);
    expect(loaded.journal.single.commitment!.clues, [
      'Cocinar',
      '',
      'Mi familia',
    ]);
    expect(loaded.journal.single.commitment!.when, entry.commitment!.when);
    final edited = await loaded.savePurpose(
      PurposeCommitment(
        path: PurposePath.metaphysics,
        belief: 'Para mí es más difícil',
        intention: 'Puedo dar un paso a mi ritmo.',
        action: 'Pedir apoyo para mi proyecto.',
        when: DateTime.now().add(const Duration(days: 2)),
      ),
      remind: true,
      previous: loaded.journal.single,
    );
    expect(edited.id, entry.id);
    expect(reminders.scheduled.length, 1);
    expect(
      Preferences(storage).journal.single.commitment!.intention,
      'Puedo dar un paso a mi ritmo.',
    );
    await loaded.deleteEntry(edited);
    expect(reminders.scheduled, isEmpty);
    expect(Preferences(storage).journal, isEmpty);
  });

  test('No reminder permission requested unless opted in; denying it never claims success', () async {
    final prefs = Preferences(storage, reminders: reminders);
    final entry = await prefs.savePurpose(reflection(), remind: false);
    expect(reminders.permissionRequests, 0);
    expect(entry.commitment!.reminderId, isNull);
    reminders.allowed = false;
    await expectLater(
      prefs.savePurpose(reflection(), remind: true),
      throwsStateError,
    );
    expect(prefs.journal.length, 1);
    expect(reminders.scheduled, isEmpty);
  });

  test(
    'Failed storage rolls back newly scheduled reminder and allows retry',
    () async {
      final prefs = FailingPreferences(storage, reminders: reminders);
      await expectLater(
        prefs.savePurpose(reflection(), remind: true),
        throwsStateError,
      );
      expect(prefs.journal, isEmpty);
      expect(reminders.scheduled, isEmpty);
      expect(storage.getString('journal'), isNull);
      prefs.fail = false;
      await prefs.savePurpose(reflection(), remind: true);
      expect(Preferences(storage).journal.length, 1);
      expect(reminders.scheduled.length, 1);
    },
  );

  test(
    'Schedule errors and invalid input preserve the previous record',
    () async {
      final prefs = Preferences(storage, reminders: reminders);
      final original = await prefs.savePurpose(reflection(), remind: false);
      reminders.failSchedule = true;
      await expectLater(
        prefs.savePurpose(reflection(), remind: true, previous: original),
        throwsStateError,
      );
      expect(
        Preferences(storage).journal.single.commitment!.reminderId,
        isNull,
      );
      await expectLater(
        prefs.savePurpose(reflection(when: DateTime(2020)), remind: false),
        throwsArgumentError,
      );
      expect(prefs.journal.length, 1);
    },
  );

  test(
    'Rejected platform writes leave no phantom entry in the preferences cache',
    () async {
      final store = RejectingStore();
      SharedPreferencesStorePlatform.instance = store;
      final prefs = Preferences(storage, reminders: reminders);
      final original = await prefs.savePurpose(reflection(), remind: true);
      final oldMoment = original.commitment!.when;
      store.reject = true;
      await expectLater(
        prefs.savePurpose(
          reflection(when: oldMoment.add(const Duration(days: 2))),
          remind: true,
          previous: original,
        ),
        throwsStateError,
      );
      expect(Preferences(storage).journal.single.commitment!.when, oldMoment);
      expect(reminders.scheduled[original.commitment!.reminderId], oldMoment);
      await expectLater(prefs.deleteEntry(original), throwsStateError);
      expect(Preferences(storage).journal.single.id, original.id);
      expect(reminders.scheduled[original.commitment!.reminderId], oldMoment);
      store.reject = false;
      await prefs.deleteEntry(original);
      expect(Preferences(storage).journal, isEmpty);
      expect(reminders.scheduled, isEmpty);
    },
  );

  testWidgets(
    'Small screen with keyboard and enlarged text keeps input and save accessible',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final prefs = Preferences(storage);
      await tester.pumpWidget(
        MaterialApp(
          theme: mantraliaTheme(),
          home: PurposeFlow(
            preferences: prefs,
            initialStep: PurposeStep.action,
            entry: JournalEntry(
              id: 'keyboard',
              practice: 'Ikigai',
              note: '',
              createdAt: DateTime.now(),
              commitment: reflection(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Cocinar juntos.');
      await tester.ensureVisible(find.text('Guardar mi compromiso'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Guardar mi compromiso'),
            )
            .onPressed,
        isNotNull,
      );
    },
  );

  testWidgets(
    'Metaphysics preserves drafts on back, validates and saves explicit responses',
    (tester) async {
      final prefs = Preferences(storage, reminders: reminders);
      await tester.pumpWidget(
        MantraliaApp(preferences: prefs, initialRoute: '/purpose'),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.text('Explorar mi intención'));
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Continuar con mi elección'),
            )
            .onPressed,
        isNull,
      );
      await tap(tester, find.text('No estoy listo todavía'));
      await tap(tester, find.text('Continuar con mi elección'));
      await tester.enterText(
        find.byType(TextField),
        'Hoy elijo comenzar sin saberlo todo.',
      );
      await tap(tester, find.text('Volver a mi creencia'));
      await tap(tester, find.text('Continuar con mi elección'));
      expect(find.text('Hoy elijo comenzar sin saberlo todo.'), findsOneWidget);
      await tap(tester, find.text('Hacer una pausa con mi intención'));
      await tap(tester, find.text('Elegir mi siguiente paso'));
      expect(prefs.journal, isEmpty);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Guardar mi compromiso'),
            )
            .onPressed,
        isNull,
      );
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse,
      );
      await tester.enterText(
        find.byType(TextField),
        'Escribir la primera página.',
      );
      await chooseMoment(tester);
      await tap(tester, find.text('Guardar mi compromiso'));
      expect(find.text('Compromiso guardado'), findsOneWidget);
      final loaded = Preferences(storage);
      expect(
        loaded.journal.single.commitment!.belief,
        'No estoy listo todavía',
      );
      expect(
        loaded.journal.single.commitment!.intention,
        'Hoy elijo comenzar sin saberlo todo.',
      );
      expect(
        loaded.journal.single.commitment!.action,
        'Escribir la primera página.',
      );
      expect(reminders.permissionRequests, 0);
      await tap(tester, find.text('Ver mi compromiso'));
      await tester.enterText(find.byType(TextField), 'Escribir dos páginas.');
      await tap(tester, find.text('Guardar mi compromiso'));
      expect(
        Preferences(storage).journal.single.commitment!.action,
        'Escribir dos páginas.',
      );
      expect(prefs.journal.length, 1);
    },
  );

  testWidgets(
    'Ikigai requires one real answer; failed save keeps text and supports retry',
    (tester) async {
      final prefs = FailingPreferences(storage, reminders: reminders);
      await tester.pumpWidget(
        MantraliaApp(preferences: prefs, initialRoute: '/ikigai'),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.text('Explorar lo que me mueve'));
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(
                FilledButton,
                'Elegir una acción con sentido',
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.enterText(
        find.byType(TextField).first,
        'Cocinar con mi familia',
      );
      await tap(tester, find.text('Elegir una acción con sentido'));
      await tester.enterText(
        find.byType(TextField),
        'Elegir una receta juntos.',
      );
      await chooseMoment(tester);
      await tap(tester, find.text('Guardar mi compromiso'));
      expect(find.text('Compromiso guardado'), findsNothing);
      expect(find.textContaining('Tu texto sigue aquí'), findsOneWidget);
      expect(find.text('Elegir una receta juntos.'), findsOneWidget);
      expect(prefs.journal, isEmpty);
      prefs.fail = false;
      await tap(tester, find.text('Guardar mi compromiso'));
      expect(find.text('Compromiso guardado'), findsOneWidget);
      expect(Preferences(storage).journal.single.commitment!.clues, [
        'Cocinar con mi familia',
        '',
        '',
      ]);
    },
  );

  testWidgets('Omitting an action creates no activity or success state', (
    tester,
  ) async {
    final prefs = Preferences(storage);
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/ikigai'),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Explorar lo que me mueve'));
    await tester.enterText(find.byType(TextField).first, 'Leer');
    await tap(tester, find.text('Elegir una acción con sentido'));
    await tap(tester, find.text('Terminar sin guardar'));
    expect(prefs.journal, isEmpty);
    expect(storage.getString('journal'), isNull);
    expect(find.text('Compromiso guardado'), findsNothing);
  });
}
