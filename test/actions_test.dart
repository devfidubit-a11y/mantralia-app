import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/core/action_store.dart';
import 'package:mantralia/core/real_action.dart';
import 'package:mantralia/core/preferences.dart';
import 'package:mantralia/core/design.dart';
import 'package:mantralia/features/actions.dart';

class RejectingActionStorage extends InMemorySharedPreferencesStore {
  RejectingActionStorage() : super.empty();
  bool reject = false;
  @override
  Future<bool> setValue(String valueType, String key, Object value) =>
      reject ? Future.value(false) : super.setValue(valueType, key, value);
}

Future<RealAction> select(RealActionStore store) => store.select(
  exercise: actionExercises[2],
  action: 'Escribir tres puntos.',
  criterion: 'Tres puntos escritos.',
  trigger: 'Después del café',
  minutes: 2,
);

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Preferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = Preferences(await SharedPreferences.getInstance());
  });

  test(
    'Selecting, starting and reporting partial progress never imply completion',
    () async {
      final item = await select(prefs.actions);
      expect(item.status, ActionStatus.selected);
      expect(prefs.actions.completedThisWeek(DateTime.now()), isEmpty);
      await prefs.actions.transition(item.id, ActionStatus.inProgress);
      await prefs.actions.transition(
        item.id,
        ActionStatus.partial,
        reflection: 'Pude abrir el documento.',
      );
      final loaded = Preferences(prefs.storage);
      expect(loaded.actions.active!.status, ActionStatus.partial);
      expect(loaded.actions.active!.reflection, 'Pude abrir el documento.');
      expect(loaded.actions.completedThisWeek(DateTime.now()), isEmpty);
      expect(loaded.actions.sessions, isEmpty);
      expect(loaded.actions.items.single.events.map((e) => e.name), [
        'real_action_selected',
        'real_action_started',
        'real_action_progress_reported',
      ]);
      final json = jsonDecode(
        prefs.storage.getString(RealActionStore.key)!,
      ) as Map<String, dynamic>;
      final event =
          (json['actions'] as List).single['events'].last
              as Map<String, dynamic>;
      expect(event.containsKey('reflection'), isFalse);
      expect(event['source'], 'self_reported');
    },
  );

  test(
    'Concurrent completion requests produce one completion for the action ID',
    () async {
      final item = await select(prefs.actions);
      await Future.wait([
        prefs.actions.transition(
          item.id,
          ActionStatus.completed,
          reflection: 'Pedí apoyo.',
        ),
        prefs.actions.transition(item.id, ActionStatus.completed),
      ]);
      final completed = prefs.actions.byId(item.id)!;
      expect(
        completed.events
            .where((e) => e.name == 'real_action_completion_reported')
            .length,
        1,
      );
      expect(completed.reflection, 'Pedí apoyo.');
      expect(prefs.actions.completedThisWeek(DateTime.now()).length, 1);
      expect(prefs.actions.practiceDaysThisWeek(DateTime.now()), isEmpty);
      expect(prefs.actions.active, isNull);
      await prefs.actions.transition(item.id, ActionStatus.partial);
      expect(prefs.actions.byId(item.id)!.status, ActionStatus.completed);
    },
  );

  test(
    'Only one action is active; pausing and discarding preserve history',
    () async {
      final first = await select(prefs.actions);
      await expectLater(select(prefs.actions), throwsStateError);
      await prefs.actions.transition(first.id, ActionStatus.paused);
      final second = await select(prefs.actions);
      await expectLater(
        prefs.actions.transition(first.id, ActionStatus.inProgress),
        throwsStateError,
      );
      await prefs.actions.transition(second.id, ActionStatus.discarded);
      await prefs.actions.adjust(
        first.id,
        action: 'Escribir un punto.',
        criterion: 'Un punto escrito.',
        trigger: '',
        minutes: 2,
      );
      expect(prefs.actions.active!.id, first.id);
      expect(prefs.actions.items.length, 2);
      expect(prefs.actions.byId(second.id)!.status, ActionStatus.discarded);
      expect(prefs.actions.completedThisWeek(DateTime.now()), isEmpty);
    },
  );

  test(
    'Guided practice and action writes preserve each other and remain separate',
    () async {
      final item = await select(prefs.actions);
      await prefs.actions.completePractice('session-1', 'rwVgo');
      expect(prefs.actions.byId(item.id), isNotNull);
      await prefs.actions.transition(item.id, ActionStatus.completed);
      expect(prefs.actions.sessions.length, 1);
      await Future.wait([
        prefs.actions.completePractice('session-1', 'rwVgo'),
        prefs.actions.completePractice('session-2', 'rwVgo'),
      ]);
      final loaded = Preferences(prefs.storage);
      expect(loaded.actions.items.length, 1);
      expect(loaded.actions.sessions.length, 2);
      expect(loaded.actions.practiceDaysThisWeek(DateTime.now()).length, 1);
      expect(loaded.actions.completedThisWeek(DateTime.now()).length, 1);
      expect(loaded.journal, isEmpty);
    },
  );

  test(
    'A rejected write leaves prior state and cache intact and retry succeeds',
    () async {
      final storage = RejectingActionStorage();
      SharedPreferencesStorePlatform.instance = storage;
      final item = await select(prefs.actions);
      storage.reject = true;
      await expectLater(
        prefs.actions.transition(item.id, ActionStatus.completed),
        throwsStateError,
      );
      expect(prefs.actions.byId(item.id)!.status, ActionStatus.selected);
      expect(
        Preferences(prefs.storage).actions.byId(item.id)!.status,
        ActionStatus.selected,
      );
      storage.reject = false;
      await prefs.actions.transition(item.id, ActionStatus.completed);
      expect(prefs.actions.completedThisWeek(DateTime.now()).length, 1);
    },
  );

  test('Unreadable records are retained and cannot be overwritten with empty history', () async {
    const damaged = '{"version":99,"actions":[]}';
    await prefs.storage.setString(RealActionStore.key, damaged);
    final loaded = Preferences(prefs.storage);
    expect(loaded.actions.loadFailed, isTrue);
    await expectLater(select(loaded.actions), throwsStateError);
    expect(prefs.storage.getString(RealActionStore.key), damaged);
  });

  for (final size in [
    const Size(320, 568),
    const Size(375, 667),
    const Size(390, 844),
    const Size(430, 932),
    const Size(440, 956),
    const Size(600, 960),
    const Size(932, 430),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('Action screens adapt at $size, text $scale', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        prefs = Preferences(prefs.storage);
        final item = (await tester.runAsync(() => select(prefs.actions)))!;
        for (final screen in <Widget>[
          ActionEditor(preferences: prefs),
          ActionEditor(preferences: prefs, exercise: actionExercises[2]),
          ActionDetail(preferences: prefs, id: item.id),
          ActionReport(preferences: prefs, id: item.id),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              key: UniqueKey(),
              theme: mantraliaTheme(),
              home: screen,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, -3000),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  testWidgets(
    'Action journey preserves edits, records partial progress and requires explicit completion',
    (tester) async {
      prefs = Preferences(prefs.storage);
      await tester.pumpWidget(
        MantraliaApp(preferences: prefs, initialRoute: '/actions'),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.text('Quiero empezar una tarea'));
      expect(prefs.actions.items, isEmpty);
      await tester.enterText(
        find.byKey(const ValueKey('action-trigger')),
        'Después de mi café',
      );
      await tap(tester, find.text('Elegir mi paso'));
      expect(prefs.actions.active!.status, ActionStatus.selected);
      await tap(tester, find.text('Empezar mi paso'));
      expect(prefs.actions.active!.status, ActionStatus.inProgress);
      await tap(tester, find.text('¿Cómo me fue?'));
      await tap(tester, find.text('Avancé una parte'));
      await tester.enterText(
        find.byKey(const ValueKey('action-reflection')),
        'Hice el primer punto.',
      );
      await tap(tester, find.text('Guardar mi registro'));
      expect(prefs.actions.active!.status, ActionStatus.partial);
      expect(prefs.actions.completedThisWeek(DateTime.now()), isEmpty);
      await tap(tester, find.text('¿Cómo me fue?'));
      await tap(tester, find.text('Lo hice'));
      await tap(tester, find.text('Guardar mi registro'));
      expect(prefs.actions.completedThisWeek(DateTime.now()).length, 1);
      expect(prefs.actions.sessions, isEmpty);
      expect(find.text('Lo que hiciste\ntambién cuenta.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('An expired optional timer leaves the action in progress', (
    tester,
  ) async {
    prefs = Preferences(prefs.storage);
    final item = (await tester.runAsync(() => select(prefs.actions)))!;
    await tester.runAsync(
      () => prefs.actions.transition(item.id, ActionStatus.inProgress),
    );
    var clock = DateTime.now();
    await tester.pumpWidget(
      MaterialApp(
        theme: mantraliaTheme(),
        home: ActionDetail(preferences: prefs, id: item.id, clock: () => clock),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Activar temporizador'));
    clock = clock.add(const Duration(minutes: 3));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.textContaining('El tiempo terminó.'), findsOneWidget);
    expect(prefs.actions.active!.status, ActionStatus.inProgress);
    expect(prefs.actions.completedThisWeek(DateTime.now()), isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Exploration search finds categories and handles no results', (
    tester,
  ) async {
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/home'),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Explorar'));
    await tester.enterText(find.byType(TextField), 'gratitud');
    await tester.pumpAndSettle();
    expect(find.text('Abundancia'), findsOneWidget);
    expect(find.text('Meditación'), findsNothing);
    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pumpAndSettle();
    expect(find.textContaining('No encontramos esa práctica.'), findsOneWidget);
    await tap(tester, find.text('Ver todo'));
    expect(find.text('Meditación'), findsOneWidget);
  });

  testWidgets(
    'Omitting check-in creates no event and stays dismissed during the visit',
    (tester) async {
      prefs = Preferences(prefs.storage);
      final item = (await tester.runAsync(() => select(prefs.actions)))!;
      await tester.runAsync(
        () => prefs.actions.transition(item.id, ActionStatus.inProgress),
      );
      final before = prefs.actions.byId(item.id)!.events.length;
      await tester.pumpWidget(
        MantraliaApp(preferences: prefs, initialRoute: '/home'),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.text('Ahora no'));
      expect(find.text('¿Cómo te fue con tu paso?'), findsNothing);
      await tap(tester, find.byTooltip('Explorar'));
      await tap(tester, find.byTooltip('Hoy'));
      expect(find.text('¿Cómo te fue con tu paso?'), findsNothing);
      expect(prefs.actions.byId(item.id)!.events.length, before);
      expect(Preferences(prefs.storage).actions.dismissedCheckIns, isEmpty);
    },
  );
}
