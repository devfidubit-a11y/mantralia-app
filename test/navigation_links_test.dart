import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/core/preferences.dart';
import 'package:mantralia/features/immersive.dart';

import 'app_test.dart' show prefs, tapVisible;

void main() {
  testWidgets('Cerrar una oferta abierta por enlace regresa a Suscripción', (
    tester,
  ) async {
    await tester.pumpWidget(
      MantraliaApp(
        preferences: await prefs(),
        initialRoute: '/paywall/mensual',
      ),
    );
    await tester.pumpAndSettle();

    await tapVisible(tester, find.bySemanticsLabel('Cerrar'));
    expect(find.text('Suscripción').hitTestable(), findsOneWidget);
  });

  testWidgets(
    'Volver a mi pregunta funciona desde una carta abierta por enlace',
    (tester) async {
      await tester.pumpWidget(
        MantraliaApp(preferences: await prefs(), initialRoute: '/tarot/card'),
      );
      await tester.pumpAndSettle();

      await tapVisible(tester, find.text('Volver a mi pregunta'));
      expect(find.text('Mi pregunta').hitTestable(), findsOneWidget);
    },
  );

  testWidgets(
    'El idioma se aplica al dispositivo y Continuar vuelve a Perfil',
    (tester) async {
      final preferences = await prefs();
      await tester.pumpWidget(
        MantraliaApp(preferences: preferences, initialRoute: '/language'),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Tu elección se guarda en este dispositivo.'),
        findsOneWidget,
      );
      await tapVisible(tester, find.text('Inglés'));
      expect(preferences.language, 'en');
      await tapVisible(tester, find.text('Volver al perfil'));
      expect(
        find.text('Tus intenciones y preferencias.').hitTestable(),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'La personalización se retoma en el último paso al abrir la app',
    (tester) async {
      final preferences = await prefs();
      await tester.pumpWidget(
        MantraliaApp(preferences: preferences, initialRoute: '/welcome'),
      );
      await tester.pumpAndSettle();

      await tapVisible(tester, find.text('Preparar mi práctica'));
      await tapVisible(tester, find.text('Empezar'));
      await tapVisible(tester, find.text('Continuar'));
      expect(find.text('LO QUE TE INTERRUMPE'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MantraliaApp(preferences: Preferences(preferences.storage)),
      );
      await tester.pumpAndSettle();
      expect(find.text('LO QUE TE INTERRUMPE'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('ÚLTIMOS 7 DÍAS'), findsOneWidget);
    },
  );

  testWidgets('Las 11 tarjetas de las tres galerías abren su propia práctica', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(440, 956);
    addTearDown(tester.view.reset);
    final preferences = await prefs();

    for (final (route, items) in [
      ('/explore/moment', shelfPractices),
      ('/explore/breathing', shelfBreathing),
      ('/explore/meditations', shelfMeditations),
    ]) {
      await tester.pumpWidget(
        MantraliaApp(
          key: ValueKey(route),
          preferences: preferences,
          initialRoute: route,
        ),
      );
      await tester.pumpAndSettle();
      for (final item in items) {
        final title = find.text(item.title);
        if (title.evaluate().isEmpty) {
          await tapVisible(tester, find.byTooltip('Página siguiente'));
        }
        await tapVisible(tester, title);
        expect(title.hitTestable(), findsOneWidget, reason: item.title);
        if (item.route == null) {
          final action = item.breathing ? 'Empezar a respirar' : 'Empezar';
          expect(find.text('$action · ${item.minutes} min'), findsOneWidget);
        } else {
          expect(find.text('Comenzar · ${item.minutes} min'), findsOneWidget);
        }
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(title.hitTestable(), findsOneWidget, reason: item.title);
      }
    }
  });

  testWidgets(
    'Mis planes abre el programa y su práctica por acciones distintas',
    (tester) async {
      final preferences = await prefs({
        'journey': jsonEncode({
          'deja': 9,
          'silva_completed': [1, 3],
          'silva': 2,
        }),
      });
      await tester.pumpWidget(
        MantraliaApp(preferences: preferences, initialRoute: '/programs'),
      );
      await tester.pumpAndSettle();

      await tapVisible(tester, find.text('Deja de ser tú'));
      expect(find.text('PROGRAMA GUIADO').hitTestable(), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tapVisible(tester, find.text('Notar la tensión · 15 min'));
      expect(find.text('15:00'), findsOneWidget);
      expect(preferences.journeyCount('deja'), 9);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tapVisible(tester, find.text('Respirar y contar · 10 min'));
      expect(find.text('10:00'), findsOneWidget);
      await tapVisible(tester, find.byTooltip('Ir al diario'));
      await tapVisible(tester, find.text('Salir sin guardar'));
      expect(preferences.silvaCompleted, {1, 3});
    },
  );

  testWidgets('La última práctica confirmada abre el cierre del programa', (
    tester,
  ) async {
    final preferences = await prefs({
      'journey': jsonEncode({'deja': 27}),
    });
    await tester.pumpWidget(
      MantraliaApp(preferences: preferences, initialRoute: '/program/deja'),
    );
    await tester.pumpAndSettle();

    await tapVisible(
      tester,
      find.textContaining('Continuar · Integrar el recorrido'),
    );
    expect(find.text('12:00'), findsOneWidget);
    await tapVisible(tester, find.text('Terminar y escribir'));
    expect(preferences.journeyCount('deja'), 27);
    await tapVisible(tester, find.text('Continuar sin guardar la nota'));
    expect(preferences.journeyCount('deja'), 28);
    expect(find.text('PROGRAMA COMPLETADO'), findsOneWidget);
  });
}
