import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/core/preferences.dart';
import 'package:mantralia/core/design.dart';
import 'package:mantralia/features/dashboard.dart';
import 'package:mantralia/features/personalization.dart';
import 'package:mantralia/features/purpose.dart';
import 'package:mantralia/core/commitment.dart';

Future<Preferences> preferences() async {
  SharedPreferences.setMockInitialValues({});
  return Preferences(await SharedPreferences.getInstance());
}

Future<void> tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  _translationTests();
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
      testWidgets('Layout ${size.width}×${size.height} text $scale', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final prefs = await preferences();
        for (final route in [
          '/splash',
          '/welcome/1',
          '/welcome/2',
          '/welcome/3',
          '/home',
          '/mood',
          '/mood/activity',
          '/login',
          '/register',
          '/recover',
          '/meditations',
          '/calm',
          '/calm/guide',
          '/calm/close',
          '/personalize',
          '/purpose',
          '/metaphysics',
          '/ikigai',
          '/diary',
          '/steps',
          '/steps/notes',
          '/progress',
          '/actions',
          '/experiences',
          '/profile',
          '/plan',
          '/plan/energy',
          '/plan/topics',
        ]) {
          await tester.pumpWidget(
            MantraliaApp(
              key: UniqueKey(),
              preferences: prefs,
              initialRoute: route,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: route);
          if (route == '/home') {
            for (final label in ['Explorar', 'Mis pasos', 'Tú']) {
              await tapVisible(tester, find.byTooltip(label).last);
              expect(
                tester.takeException(),
                isNull,
                reason: '$label $size text $scale',
              );
            }
          }
          // Render the content below the fold as well as the initial viewport.
          final scrolls = find.byType(SingleChildScrollView);
          if (scrolls.evaluate().isNotEmpty) {
            await tester.drag(scrolls.first, const Offset(0, -2000));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '$route scrolled');
          }
        }
        for (final step in [
          PurposeStep.intention,
          PurposeStep.pause,
          PurposeStep.clues,
          PurposeStep.action,
          PurposeStep.saved,
        ]) {
          final value = PurposeCommitment(
            path: step == PurposeStep.clues
                ? PurposePath.ikigai
                : PurposePath.metaphysics,
            action: 'Dedicar diez minutos a aprender.',
            when: DateTime.now().add(const Duration(days: 2)),
            belief: 'Puedo aprender',
            intention: 'Hoy elijo empezar.',
            clues: const ['Crear algo', '', 'Mi familia'],
          );
          await tester.pumpWidget(
            MaterialApp(
              key: UniqueKey(),
              theme: mantraliaTheme(),
              home: PurposeFlow(
                preferences: prefs,
                initialStep: step,
                entry: JournalEntry(
                  id: 'layout',
                  practice: 'Metafísica',
                  note: '',
                  createdAt: DateTime.now(),
                  commitment: value,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '$step $size text $scale',
          );
          await tester.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, -2500),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '$step scrolled $size text $scale',
          );
        }
      });
    }
  }

  for (final page in [1, 2, 3, 4, 5]) {
    testWidgets('Ir a Hoy desde bienvenida $page no inicia una práctica', (
      tester,
    ) async {
      final prefs = await preferences();
      await tester.pumpWidget(
        MantraliaApp(preferences: prefs, initialRoute: '/welcome/$page'),
      );
      await tester.pumpAndSettle();
      final exit = find.widgetWithText(TextButton, 'Ir a Hoy');
      expect(exit.hitTestable(), findsOneWidget);
      await tester.tap(exit);
      await tester.pumpAndSettle();
      final headline = find.text('Tu meditación de hoy');
      expect(headline, findsOneWidget);
      expect(Navigator.of(tester.element(headline)).canPop(), isFalse);
      expect(prefs.welcomeSeen, isTrue);
      expect(prefs.journal, isEmpty);
      expect(prefs.intention, isNull);
    });
  }

  testWidgets(
    'Explorar muestra las categorías de Pencil y conserva su pestaña en las colecciones',
    (tester) async {
      await tester.pumpWidget(
        MantraliaApp(
          preferences: await preferences(),
          initialRoute: '/explore',
        ),
      );
      await tester.pumpAndSettle();
      for (final label in [
        'Meditación',
        'Manifestación',
        'Peticiones al universo',
        'Prosperidad',
        'Abundancia',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      for (final (label, title) in [
        ('Prosperidad', 'Tu próximo paso'),
        ('Abundancia', 'Tres cosas que valoras'),
      ]) {
        await tapVisible(tester, find.text(label));
        expect(find.text(title), findsOneWidget);
        expect(find.byTooltip('Explorar'), findsOneWidget);
        expect(find.byType(HomeScreen), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Meditación'), findsOneWidget);
      }
    },
  );

  testWidgets('Mis pasos y su editor comparten los colores de Hoy', (
    tester,
  ) async {
    await tester.pumpWidget(
      MantraliaApp(preferences: await preferences(), initialRoute: '/home'),
    );
    await tester.pumpAndSettle();
    final homeBackground = tester
        .widget<Scaffold>(find.byType(Scaffold))
        .backgroundColor;
    Color? buttonColor(String label) => tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, label))
        .style!
        .backgroundColor!
        .resolve({});
    final homePrimary = buttonColor('Empezar');
    await tapVisible(tester, find.byTooltip('Mis pasos'));
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      homeBackground,
    );
    expect(buttonColor('Añadir tarea'), homePrimary);
    final selected = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Pendientes'),
    );
    expect(selected.style!.backgroundColor!.resolve({}), Colors.white);
    expect(
      selected.style!.foregroundColor!.resolve({}),
      const Color(0xFF080C10),
    );
    await tapVisible(tester, find.text('Añadir tarea'));
    expect(buttonColor('Guardar tarea'), homePrimary);
    final inputTheme = Theme.of(tester.element(find.byType(TextField)))
        .inputDecorationTheme;
    expect(inputTheme.focusedBorder!.borderSide.color, editorialBlue);
  });

  testWidgets('Mis pasos guarda tareas, permite deshacer y busca anotaciones', (
    tester,
  ) async {
    final prefs = await preferences();
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/steps'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Aún no tienes pendientes'), findsOneWidget);
    await tapVisible(tester, find.text('Añadir tarea'));
    await tester.enterText(find.byType(TextField), 'Preparar el cuaderno');
    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Hoy'));
    await tapVisible(tester, find.text('Guardar tarea'));
    expect(prefs.journal.single.task, isTrue);
    expect(prefs.journal.single.due, isNotNull);
    await tapVisible(tester, find.byTooltip('Marcar como completada'));
    expect(prefs.journal.single.done, isTrue);
    await tapVisible(tester, find.text('Tareas completadas'));
    await tapVisible(tester, find.text('Deshacer'));
    expect(prefs.journal.single.done, isFalse);
    await tapVisible(tester, find.text('Anotaciones'));
    await tapVisible(tester, find.text('Anotar'));
    await tester.enterText(find.byType(TextField).at(0), 'Una idea');
    await tester.enterText(find.byType(TextField).at(1), 'Escribir sin prisa');
    await tapVisible(tester, find.text('Guardar anotación'));
    expect(find.text('Una idea'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'sin coincidencias');
    await tester.pumpAndSettle();
    expect(find.text('Una idea'), findsNothing);
    final reloaded = Preferences(prefs.storage);
    expect(reloaded.journal.where((entry) => entry.task).single.due, isNotNull);
    expect(
      reloaded.journal.where((entry) => !entry.task).single.note,
      'Escribir sin prisa',
    );
    reloaded.dispose();
  });

  testWidgets('Tú comparte la paleta de Hoy y abre Mis pasos sin duplicarlo', (
    tester,
  ) async {
    await tester.pumpWidget(
      MantraliaApp(preferences: await preferences(), initialRoute: '/profile'),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-qRfdx')), findsOneWidget);
    expect(find.text('Mi perfil'), findsOneWidget);
    await tapVisible(tester, find.text('Editar perfil'));
    await tester.enterText(find.byType(TextFormField), 'Ana');
    await tapVisible(tester, find.text('Guardar'));
    expect(find.text('Ana'), findsOneWidget);
    final restored = Preferences(await SharedPreferences.getInstance());
    expect(restored.profileName, 'Ana');
    restored.dispose();
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      editorialBackground,
    );
    await tapVisible(tester, find.text('Anotaciones'));
    expect(find.text('Aún no has guardado anotaciones'), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Las rutas de pestañas reutilizan la navegación y su búsqueda', (
    tester,
  ) async {
    final prefs = await preferences();
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/welcome/4'),
    );
    await tester.pumpAndSettle();
    final welcome = tester.element(find.text('Ir a Hoy'));
    openMain(welcome, '/explore');
    await tester.pumpAndSettle();
    final home = find.byType(HomeScreen, skipOffstage: false);
    final shared = tester.state(home);
    await tester.enterText(find.byType(TextField), 'prosperidad');
    await tester.pumpAndSettle();
    final nav = Navigator.of(tester.element(home));
    nav.pushNamed('/plan');
    await tester.pumpAndSettle();
    await openMain(tester.element(find.text('Mi plan')), '/diary');
    await tester.pumpAndSettle();
    expect(home, findsOneWidget);
    expect(tester.state(home), same(shared));
    await tapVisible(tester, find.byTooltip('Explorar'));
    expect(find.text('prosperidad'), findsOneWidget);
    await enterApp(tester.element(home), prefs);
    await tester.pumpAndSettle();
    expect(find.text('Tu meditación de hoy'), findsOneWidget);
    expect(tester.state(home), same(shared));
    expect(nav.canPop(), isFalse);
  });

  testWidgets('Hoy sitúa Anotar a la derecha y agrupa las categorías', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MantraliaApp(preferences: await preferences(), initialRoute: '/home'),
    );
    await tester.pumpAndSettle();
    final note = tester.getRect(find.widgetWithText(TextButton, 'Anotar'));
    expect(note.right, greaterThan(340));
    final categories = ['Meditar', 'Escribir', 'Actuar', 'Rituales'];
    final tops = categories.map(
      (label) =>
          tester.getTopLeft(find.widgetWithText(OutlinedButton, label)).dy,
    );
    expect(tops.toSet(), hasLength(1));
    await tapVisible(tester, find.text('Ver todas'));
    expect(find.text('Meditación'), findsOneWidget);
  });

  testWidgets('Hoy da espacio al arte y conserva los cuatro destinos', (
    tester,
  ) async {
    await tester.pumpWidget(
      MantraliaApp(preferences: await preferences(), initialRoute: '/home'),
    );
    await tester.pumpAndSettle();
    for (final (label, artwork, route) in const [
      ('Meditar', 'today-meditate-backdrop', '/meditations'),
      ('Escribir', 'today-write-backdrop', '/welcome/petition'),
      ('Actuar', 'today-act-backdrop', '/actions'),
      ('Rituales', 'today-rituals-backdrop', '/purpose'),
    ]) {
      final button = find.widgetWithText(OutlinedButton, label);
      final background = find.descendant(
        of: button,
        matching: find.byKey(ValueKey(artwork)),
      );
      final card = tester.getRect(button);
      final art = tester.getRect(background);
      expect(art.center.dx, closeTo(card.center.dx, 0.01));
      expect(art.top - card.top, greaterThanOrEqualTo(8));
      expect(
        tester.getTopLeft(find.text(label)).dy - art.bottom,
        greaterThanOrEqualTo(6),
      );
      expect(
        tester.widget<SvgPicture>(background).excludeFromSemantics,
        isTrue,
      );
      await tapVisible(tester, button);
      expect(
        ModalRoute.of(tester.element(find.byType(Scaffold).first))
            ?.settings
            .name,
        route,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Hoy no usa fondos tintados en sus acciones', (tester) async {
    await tester.pumpWidget(
      MantraliaApp(preferences: await preferences(), initialRoute: '/home'),
    );
    await tester.pumpAndSettle();
    for (final label in ['Meditar', 'Escribir', 'Actuar', 'Rituales']) {
      final style = tester
          .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, label))
          .style!;
      expect(style.backgroundColor!.resolve({}), buttonSurface, reason: label);
      expect(style.foregroundColor!.resolve({}), inkButton, reason: label);
    }
    // Anotar vive sobre una tarjeta blanca: necesita su propio relieve.
    final note = tester
        .widget<TextButton>(find.widgetWithText(TextButton, 'Anotar'))
        .style!;
    expect(note.backgroundColor!.resolve({}), buttonSurface);
    expect(note.foregroundColor!.resolve({}), inkButton);
    expect(
      note.side!.resolve({})!.color,
      editorialLine,
      reason: 'el borde separa Anotar de la tarjeta blanca',
    );
    final bar = find.byKey(const ValueKey('main-navigation'));
    final nav = tester.widget<Container>(bar).decoration! as BoxDecoration;
    expect(nav.color, isNot(editorialSelection));
    expect(nav.color, isNot(Colors.black));
  });

  testWidgets('Hoy usa dos columnas en pt-BR con texto al doble', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({'language': 'pt'});
    final prefs = Preferences(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/home'),
    );
    await tester.pumpAndSettle();
    final cards = [
      for (final label in ['Meditar', 'Escrever', 'Agir', 'Rituais'])
        tester.getRect(find.widgetWithText(OutlinedButton, label)),
    ];
    expect(cards.map((card) => card.top).toSet(), hasLength(2));
    expect(
      cards.every((card) => card.width >= 48 && card.height >= 48),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Hoy mantiene visible y táctil la acción editorial con texto ampliado',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MantraliaApp(preferences: await preferences(), initialRoute: '/home'),
      );
      await tester.pumpAndSettle();
      final start = find.widgetWithText(FilledButton, 'Empezar');
      expect(tester.getSize(start).height, greaterThanOrEqualTo(44));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Hoy y su barra usan el diseño claro aun con el sistema oscuro', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(
      MantraliaApp(preferences: await preferences(), initialRoute: '/home'),
    );
    await tester.pumpAndSettle();
    final home = find.byType(HomeScreen);
    expect(Theme.of(tester.element(home)).brightness, Brightness.light);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      const Color(0xFFF5F7FA),
    );
    final nav = find.byKey(const ValueKey('main-navigation'));
    for (final (label, glyph) in [
      ('Hoy', 'house'),
      ('Explorar', 'compass'),
      ('Mis pasos', 'notebook-pen'),
      ('Tú', 'user'),
    ]) {
      expect(
        find.descendant(
          of: find.descendant(of: nav, matching: find.byTooltip(label)),
          matching: find.byKey(ValueKey(glyph)),
        ),
        findsOneWidget,
      );
    }
    for (final glyph in ['flower-2', 'list-checks', 'list-filter']) {
      expect(find.byKey(ValueKey(glyph)), findsOneWidget);
    }
    await tapVisible(tester, find.byTooltip('Explorar'));
    expect(Theme.of(tester.element(home)).brightness, Brightness.light);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      const Color(0xFFF5F7FA),
    );
    final searchField = tester.widget<TextField>(find.byType(TextField));
    expect(searchField.decoration?.fillColor, Colors.white);
    expect(searchField.cursorColor, const Color(0xFF1F5E9E));
  });

  testWidgets('Hoy abre la guía editorial sin registrar actividad', (
    tester,
  ) async {
    final prefs = await preferences();
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/welcome/4'),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Ir a Hoy'));
    expect(find.text('Tu meditación de hoy'), findsOneWidget);
    expect(find.text('Sin tareas para hoy'), findsOneWidget);
    expect(find.byTooltip('Mis pasos'), findsOneWidget);
    expect(find.byTooltip('Tú'), findsOneWidget);
    await tapVisible(tester, find.text('Empezar'));
    expect(find.text('Notar el apoyo del cuerpo'), findsOneWidget);
    expect(prefs.actions.items, isEmpty);
    expect(prefs.journal, isEmpty);
  });

  testWidgets('Personalización desde bienvenida permite salir sin guardar', (
    tester,
  ) async {
    final prefs = await preferences();
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/welcome/5'),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Conocer la personalización'));
    await tapVisible(tester, find.text('Explorar sin personalizar'));
    expect(prefs.intention, isNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Personalizar en dos pasos'));
    await tapVisible(tester, find.text('Dormir mejor'));
    await tapVisible(tester, find.text('Continuar'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('¿Cuánto tiempo tienes?'), findsOneWidget);
    final exit = find.widgetWithText(TextButton, 'Ir a Hoy');
    expect(exit.hitTestable(), findsOneWidget);
    await tester.tap(exit);
    await tester.pumpAndSettle();
    expect(find.text('Tu meditación de hoy'), findsOneWidget);
    expect(prefs.intention, isNull);
    expect(prefs.moment, isNull);
    expect(prefs.journal, isEmpty);
  });

  testWidgets(
    'La cabecera del onboarding mantiene Ir a Hoy a la derecha y sale sin guardar',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final prefs = await preferences();
      await tester.pumpWidget(
        MantraliaApp(preferences: prefs, initialRoute: '/welcome/personalize'),
      );
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Personalizar en dos pasos'));
      await tapVisible(tester, find.text('Dormir mejor'));
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, 2500),
      );
      await tester.pumpAndSettle();
      final exit = find.widgetWithText(TextButton, 'Ir a Hoy');
      expect(exit, findsOneWidget);
      expect(exit.hitTestable(), findsOneWidget);
      final logo = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is SvgPicture,
          description: 'marca Mantralia',
        ),
      );
      final rect = tester.getRect(exit);
      expect(rect.overlaps(logo), isFalse);
      expect(rect.center.dx, greaterThan(logo.center.dx));
      final bar = tester.getRect(find.byType(Stack).first);
      expect(
        logo.center.dx,
        closeTo(bar.center.dx, 0.5),
        reason: 'la marca debe quedar centrada en la cabecera',
      );
      final back = find.byTooltip('Volver');
      expect(back, findsOneWidget);
      expect(rect.overlaps(tester.getRect(back)), isFalse);
      await tester.tap(exit);
      await tester.pumpAndSettle();
      expect(find.text('Tu meditación de hoy'), findsOneWidget);
      expect(prefs.welcomeSeen, isTrue);
      expect(prefs.intention, isNull);
      expect(prefs.journal, isEmpty);
      expect(prefs.actions.items, isEmpty);
    },
  );

  testWidgets('Las cabeceras de acceso centran la marca sin solapar Volver', (
    tester,
  ) async {
    for (final route in ['/login', '/register', '/recover']) {
      await tester.pumpWidget(
        MantraliaApp(preferences: await preferences(), initialRoute: route),
      );
      await tester.pumpAndSettle();
      final lockup = tester.getRect(
        find
            .ancestor(
              of: find.text('mantralia'),
              matching: find.byWidgetPredicate((w) => w is Row),
            )
            .first,
      );
      final bar = tester.getRect(
        find
            .ancestor(of: find.text('mantralia'), matching: find.byType(Stack))
            .first,
      );
      expect(
        lockup.center.dx,
        closeTo(bar.center.dx, 1),
        reason: '$route: marca descentrada',
      );
      final back = find.byTooltip('Volver');
      if (back.evaluate().isNotEmpty) {
        expect(
          lockup.overlaps(tester.getRect(back)),
          isFalse,
          reason: '$route: marca sobre Volver',
        );
      }
      expect(tester.takeException(), isNull, reason: route);
    }
  });

  testWidgets('Elegir práctica centra la marca y mantiene el título legible', (
    tester,
  ) async {
    for (final size in [const Size(320, 568), const Size(430, 932)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MantraliaApp(preferences: await preferences(), initialRoute: '/mood'),
      );
      await tester.pumpAndSettle();
      final mark = tester.getRect(find.byType(SvgPicture).first);
      final bar = tester.getRect(
        find
            .ancestor(
              of: find.byType(SvgPicture).first,
              matching: find.byType(Stack),
            )
            .first,
      );
      expect(mark.center.dx, closeTo(bar.center.dx, 1), reason: '$size');
      expect(find.text('Elegir práctica'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });

  testWidgets('Welcome order, saved completion and returning visitor', (
    tester,
  ) async {
    final prefs = await preferences();
    await tester.pumpWidget(MantraliaApp(preferences: prefs));
    await tester.pumpAndSettle();
    expect(find.text('¿Qué deseas\ncultivar hoy?'), findsOneWidget);
    await tapVisible(tester, find.text('Descubrir las prácticas'));
    expect(find.text('Una pausa o\nuna petición.'), findsOneWidget);
    await tapVisible(tester, find.text('Elegir una meditación'));
    expect(find.text('Una meditación para este momento'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Escribir una petición al universo'));
    expect(prefs.journal, isEmpty);
    await tester.enterText(find.byType(TextField), 'Cuidar mi proyecto');
    await tapVisible(tester, find.text('Guardar en mi diario'));
    expect(prefs.journal.single.note, 'Cuidar mi proyecto');
    await tapVisible(tester, find.text('Conocer la manifestación'));
    expect(find.text('Manifestación,\npaso a paso.'), findsOneWidget);
    await tapVisible(tester, find.text('Ver todos los caminos'));
    expect(find.text('Meditación'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('Un minuto\npara ti.'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Ir a Hoy'), findsOneWidget);
    await tapVisible(tester, find.text('Escribir una petición al universo'));
    expect(find.byType(TextField), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Elegir una manifestación'));
    expect(
      ModalRoute.of(tester.element(find.byType(PurposeFlow)))?.settings.name,
      '/welcome/manifestation',
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(prefs.welcomeSeen, isFalse);
    await tapVisible(tester, find.text('Empezar con 1 minuto'));
    expect(find.text('Un minuto antes de empezar'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Ver más formas de empezar'));
    expect(find.text('¿Cómo quieres\nempezar?'), findsOneWidget);
    await tapVisible(tester, find.text('Meditar'));
    expect(find.text('Notar el apoyo del cuerpo'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Volver a la bienvenida'));
    expect(find.text('Un minuto\npara ti.'), findsOneWidget);
    expect(prefs.welcomeSeen, isFalse);
    await tapVisible(tester, find.text('Ir a Hoy'));
    expect(prefs.welcomeSeen, isTrue);
    final loaded = Preferences(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      MantraliaApp(key: UniqueKey(), preferences: loaded),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tu meditación de hoy'), findsOneWidget);
  });

  testWidgets('Las emociones abren su guía sin guardar una anotación', (
    tester,
  ) async {
    final prefs = await preferences();
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/mood'),
    );
    await tester.pumpAndSettle();
    expect(find.text('¿Cómo te sientes hoy?'), findsOneWidget);
    for (final (mood, guide) in const [
      ('En calma', 'La imagen del día'),
      ('Con energía', 'Primer paso de 5 minutos'),
      ('Con estrés', 'Un minuto antes de empezar'),
      ('Triste', 'Compasión breve'),
      ('Con cansancio', 'Notar el apoyo del cuerpo'),
      ('No sé aún', 'Escribir durante tres minutos'),
    ]) {
      await tapVisible(tester, find.text(mood));
      expect(find.text(guide), findsOneWidget);
      expect(prefs.journal, isEmpty);
      await tapVisible(tester, find.byTooltip('Volver'));
    }
    await tapVisible(tester, find.text('Elegir por actividad'));
    expect(find.text('¿Qué quieres hacer ahora?'), findsOneWidget);
    for (final (activity, guide) in const [
      ('Parar un momento', 'Un minuto antes de empezar'),
      ('Empezar una tarea', 'Primer paso de 5 minutos'),
      ('Anotar lo que pienso', 'Escribir durante tres minutos'),
      ('Cerrar el día', 'Cerrar el día'),
    ]) {
      await tapVisible(tester, find.text(activity));
      expect(find.text(guide), findsOneWidget);
      expect(prefs.journal, isEmpty);
      await tapVisible(tester, find.byTooltip('Volver'));
    }
  });

  testWidgets('Preferences adapt, navigate back, and persist across reload', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final prefs = await preferences();
    await tester.pumpWidget(
      MaterialApp(
        theme: mantraliaTheme(),
        home: PersonalizationScreen(preferences: prefs),
      ),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Personalizar en dos pasos'));
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continuar'))
          .onPressed,
      isNull,
    );
    await tapVisible(tester, find.text('Dormir mejor'));
    await tapVisible(tester, find.text('Continuar'));
    await tapVisible(tester, find.text('15'));
    await tapVisible(tester, find.text('Antes de dormir'));
    await tapVisible(tester, find.text('Ver mi primera práctica'));
    expect(find.text('Pendientes de mañana'), findsOneWidget);
    expect(find.text('15 min disponibles · Sin recordatorio'), findsOneWidget);
    await tapVisible(tester, find.text('Cambiar mi intención'));
    await tapVisible(tester, find.text('Continuar'));
    await tapVisible(tester, find.text('Ver mi primera práctica'));
    await tapVisible(tester, find.text('Comenzar esta práctica'));
    expect(find.text('Termina el día descansando'), findsWidgets);
    final loaded = Preferences(await SharedPreferences.getInstance());
    expect(loaded.intention, 'Dormir mejor');
    expect(loaded.minutes, 15);
    expect(loaded.moment, 'Antes de dormir');
    expect(tester.takeException(), isNull);
  });

  testWidgets('A failed plan save keeps the rhythm step and allows retry', (
    tester,
  ) async {
    final initial = await preferences();
    final prefs = _RetryPreferences(initial.storage);
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/welcome/personalize'),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Personalizar en dos pasos'));
    await tapVisible(tester, find.text('Dormir mejor'));
    await tapVisible(tester, find.text('Continuar'));
    await tapVisible(tester, find.text('Antes de dormir'));
    await tapVisible(tester, find.text('Ver mi primera práctica'));
    expect(find.text('¿Cuánto tiempo tienes?'), findsOneWidget);
    expect(find.textContaining('No pudimos guardar'), findsOneWidget);
    expect(prefs.intention, isNull);
    await tapVisible(tester, find.text('Ver mi primera práctica'));
    expect(find.text('Tu primera práctica'), findsWidgets);
    expect(prefs.intention, 'Dormir mejor');
  });

  testWidgets('Optional plan settings persist and limit topics to two', (
    tester,
  ) async {
    final prefs = await preferences();
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/plan'),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Energía'));
    expect(find.byType(Image), findsOneWidget);
    expect(
      tester.widget<Image>(find.byType(Image)).image,
      const AssetImage('assets/images/onboarding-energy.webp'),
    );
    await tapVisible(tester, find.text('Variable'));
    await tapVisible(tester, find.byTooltip('Volver'));
    expect(prefs.energy, isNull);
    await tapVisible(tester, find.text('Energía'));
    await tapVisible(tester, find.text('Variable'));
    await tapVisible(tester, find.text('Guardar mi preferencia'));
    expect(find.text('Mi plan'), findsOneWidget);
    await tapVisible(tester, find.text('Temas'));
    expect(
      tester.widget<Image>(find.byType(Image)).image,
      const AssetImage('assets/images/onboarding-topics.webp'),
    );
    await tapVisible(tester, find.text('Mi mente no para'));
    await tapVisible(tester, find.text('Me cuesta dormir'));
    await tapVisible(tester, find.text('Sueños y emociones'));
    await tapVisible(tester, find.text('Guardar mis temas'));
    expect(find.text('Mi plan'), findsOneWidget);
    final loaded = Preferences(await SharedPreferences.getInstance());
    await tapVisible(tester, find.text('Temas'));
    await tapVisible(tester, find.text('Mi mente no para'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(prefs.topics, ['Mi mente no para', 'Me cuesta dormir']);
    expect(loaded.energy, 'Variable');
    expect(loaded.topics, ['Mi mente no para', 'Me cuesta dormir']);
    expect(loaded.welcomeSeen, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Diary saves explicit data and no note is preselected', (
    tester,
  ) async {
    final prefs = await preferences();
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/calm/close'),
    );
    await tester.pumpAndSettle();
    expect(prefs.journal, isEmpty);
    await tapVisible(tester, find.text('Me siento igual'));
    await tester.enterText(find.byType(TextField), 'Dar un paso pequeño.');
    await tapVisible(tester, find.text('Guardar en mi diario'));
    final loaded = Preferences(await SharedPreferences.getInstance());
    expect(loaded.journal.single.note, 'Dar un paso pequeño.');
    expect(loaded.journal.single.feeling, 'Me siento igual');
    await loaded.deleteEntry(loaded.journal.single);
    final reloaded = Preferences(await SharedPreferences.getInstance());
    expect(reloaded.journal, isEmpty);
  });

  testWidgets(
    'Authentication never simulates account access or email sending',
    (tester) async {
      await tester.pumpWidget(
        MantraliaApp(
          preferences: await preferences(),
          initialRoute: '/recover',
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'persona@example.com',
      );
      await tapVisible(tester, find.text('Enviar enlace'));
      expect(
        find.textContaining('No se ha enviado ningún correo.'),
        findsOneWidget,
      );
    },
  );
}

class _RetryPreferences extends Preferences {
  _RetryPreferences(super.storage);
  bool _fail = true;

  @override
  Future<void> personalize(String selected, int duration, String? time) async {
    if (_fail) {
      _fail = false;
      throw StateError('Simulated write failure');
    }
    await super.personalize(selected, duration, time);
  }
}

void _translationTests() {
  // Regresión: ninguna pantalla principal debe quedar en español con pt-BR.
  for (final route in [
    '/home',
    '/explore',
    '/steps',
    '/profile',
    '/mood',
    '/welcome/1',
    '/plan',
    '/progress',
  ]) {
    testWidgets('pt-BR: $route no deja frases en español', (tester) async {
      SharedPreferences.setMockInitialValues({
        'language': 'pt',
        'welcomeSeen': true,
      });
      final prefs = Preferences(await SharedPreferences.getInstance());
      await tester.pumpWidget(
        MantraliaApp(preferences: prefs, initialRoute: route),
      );
      await tester.pumpAndSettle();
      final seen = <String>{};
      for (final element in find.byType(Text).evaluate()) {
        final data = (element.widget as Text).data;
        if (data != null && data.trim().isNotEmpty) seen.add(data.trim());
      }
      for (final element in find.byType(Tooltip).evaluate()) {
        final message = (element.widget as Tooltip).message;
        if (message != null) seen.add(message);
      }
      // Marcas que solo aparecen en español y no en portugués.
      const spanishOnly = [
        'ción',
        'ñ',
        '¿',
        '¡',
        ' tus ',
        ' tu ',
        ' los ',
        ' las ',
        ' del ',
      ];
      final leftovers = seen
          .where(
            (text) => spanishOnly.any((m) => text.toLowerCase().contains(m)),
          )
          .toList();
      expect(
        leftovers,
        isEmpty,
        reason: 'quedan textos en español: $leftovers',
      );
    });
  }

  testWidgets('Portugais traduit la barre et Hoy sans toucher aux données', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'language': 'pt'});
    final prefs = Preferences(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/home'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sua meditação de hoje'), findsOneWidget);
    for (final label in ['Hoje', 'Explorar', 'Meus passos', 'Você']) {
      expect(find.byTooltip(label), findsOneWidget, reason: label);
    }
    expect(find.text('Hoje'), findsWidgets);
    // Los datos guardados siguen en español aunque la interfaz sea portuguesa.
    expect(prefs.intention, isNull);
  });

  testWidgets('El selector de idioma cambia la app a portugués', (
    tester,
  ) async {
    final prefs = await preferences();
    await tester.pumpWidget(
      MantraliaApp(preferences: prefs, initialRoute: '/profile'),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Tu perfil, tu práctica y tus preferencias.'),
      findsOneWidget,
    );
    await tapVisible(tester, find.text('Idioma'));
    await tester.tap(find.text('Português (Brasil)').last);
    await tester.pumpAndSettle();
    expect(prefs.language, 'pt');
    expect(
      find.text('Seu perfil, sua prática e suas preferências.'),
      findsOneWidget,
    );
    expect(find.text('Acessos rápidos'), findsOneWidget);
    final loaded = Preferences(await SharedPreferences.getInstance());
    expect(loaded.language, 'pt');
    loaded.dispose();
  });
}
