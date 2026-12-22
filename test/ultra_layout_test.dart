import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mantralia/app.dart';

import 'app_test.dart' show prefs, tapVisible;

void main() {
  setUpAll(() async {
    final font = FontLoader('Manrope');
    for (final weight in [400, 500, 600, 700, 800]) {
      font.addFont(rootBundle.load('assets/fonts/Manrope-$weight.ttf'));
    }
    await font.load();
  });

  void viewport(WidgetTester tester, Size size, {double scale = 1}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    const bars = FakeViewPadding(top: 32, bottom: 34);
    tester.view.padding = bars;
    tester.view.viewPadding = bars;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  void noVerticalScroll(WidgetTester tester, String screen) {
    for (final scroll in tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    )) {
      if (axisDirectionToAxis(scroll.axisDirection) == Axis.vertical) {
        expect(
          scroll.position.maxScrollExtent,
          lessThanOrEqualTo(0.5),
          reason: screen,
        );
      }
    }
    expect(tester.takeException(), isNull, reason: screen);
  }

  for (final size in [const Size(384, 832), const Size(432, 936)]) {
    testWidgets(
      'Pestañas principales sin scroll en ${size.width}×${size.height}',
      (tester) async {
        viewport(tester, size, scale: 1.15);
        final preferences = await prefs();
        for (final (route, visible) in [
          ('/home', 'Mis pasos'),
          ('/practices', 'Códigos sagrados'),
          ('/signals', 'Casas astrales'),
          ('/profile', 'Recorrido de bienvenida'),
        ]) {
          await tester.pumpWidget(
            MantraliaApp(
              key: ValueKey(route),
              preferences: preferences,
              initialRoute: route,
            ),
          );
          await tester.pumpAndSettle();
          noVerticalScroll(tester, route);
          expect(
            find.text(visible).hitTestable(),
            findsOneWidget,
            reason: route,
          );

          if (route == '/practices') {
            await tapVisible(tester, find.text('Sesiones'));
            noVerticalScroll(tester, 'Sesiones con portadas');
            expect(
              find.text('Reconocer oportunidades').hitTestable(),
              findsOneWidget,
            );
          }

          if (route == '/signals') {
            await tapVisible(tester, find.text('H. espejo'));
            for (final hour in ['05:05', '11:11', '17:17', '23:23']) {
              noVerticalScroll(tester, 'Horas espejo hasta $hour');
              expect(find.text(hour).hitTestable(), findsOneWidget);
              if (hour != '23:23') {
                await tapVisible(tester, find.byTooltip('Página siguiente'));
              }
            }

            await tapVisible(tester, find.text('Códigos'));
            noVerticalScroll(tester, 'Primera página de Códigos');
            await tapVisible(tester, find.byTooltip('Página siguiente'));
            noVerticalScroll(tester, 'Última página de Códigos');
            expect(find.text('888 · 888 Hz').hitTestable(), findsOneWidget);
          }
        }
      },
    );
  }

  for (final size in [const Size(384, 832), const Size(432, 936)]) {
    testWidgets('Galerías y ofertas caben en ${size.width}×${size.height}', (
      tester,
    ) async {
      viewport(tester, size, scale: 1.15);
      final preferences = await prefs();
      for (final (route, visible) in [
        ('/practices', 'Prácticas'),
        ('/onboarding', 'Empezar'),
        ('/checkin/energy', 'Continuar'),
        ('/checkin/patterns', 'Continuar'),
        ('/checkin/support', 'Continuar'),
        ('/checkin/routine', 'Crear mi semana'),
        ('/checkin/plan', 'Tu semana está lista'),
        ('/welcome', 'Iniciar sesión'),
        ('/welcome/umbral', 'Iniciar sesión'),
        ('/welcome/intencion', 'Iniciar sesión'),
        ('/welcome/paisaje', 'Iniciar sesión'),
        ('/login', 'Iniciar sesión'),
        ('/register', 'Crear mi cuenta'),
        ('/recover', 'Enviar enlace'),
        ('/recover/check', 'Reenviar enlace'),
        ('/recover/new-password', 'Solicitar un enlace'),
        ('/recover/confirm', 'Iniciar sesión'),
        ('/recover/expired', 'Solicitar otro enlace'),
        ('/first-practice', 'Métodos de práctica'),
        ('/first-practice/session', 'Guardar avance y salir'),
        ('/first-practice/completed', 'Volver al inicio'),
        ('/silva/player', 'Terminar y escribir'),
        ('/program/deja/player', 'Terminar y escribir'),
        ('/pause/water', 'Comenzar'),
        ('/pause/anxiety', 'Comenzar'),
        ('/pause/stress', 'Comenzar'),
        ('/pause/ikigai', 'Comenzar'),
        ('/pause/reconnect', 'Comenzar'),
        ('/explore/moment', 'Soltar la tensión'),
        ('/mirror/day', 'Página 3 de 6'),
        ('/silva/sessions', 'Diez meditaciones'),
        ('/explore/breathing', 'Más prácticas'),
        ('/explore/meditations', 'Bajo la luna'),
        ('/immersive/close', 'Volver al inicio'),
        ('/onboarding/oferta', 'Ahora no'),
        ('/onboarding/paywall', 'Ver plan anual'),
        ('/paywall', 'Ver detalle del plan anual'),
        ('/paywall/anual-a', 'Ver detalle del plan anual'),
        ('/paywall/anual-b', 'Ver detalle del plan anual'),
        ('/paywall/anual', 'Consultar compra anual'),
        ('/paywall/anual-b/detalle', 'Consultar compra anual'),
        ('/paywall/mensual', 'Consultar compra mensual'),
        ('/paywall/unico', 'Consultar pago único'),
        ('/paywall/regreso', 'Consultar oferta'),
      ]) {
        await tester.pumpWidget(
          MantraliaApp(
            key: ValueKey(route),
            preferences: preferences,
            initialRoute: route,
          ),
        );
        await tester.pumpAndSettle();
        noVerticalScroll(tester, route);
        expect(
          find.textContaining(visible).hitTestable(),
          findsWidgets,
          reason: route,
        );
      }
    });
  }

  testWidgets('Perfil permite llegar a todos los ajustes con texto grande', (
    tester,
  ) async {
    viewport(tester, const Size(320, 568), scale: 1.6);
    await tester.pumpWidget(
      MantraliaApp(
        preferences: await prefs({'name': 'Luna García del Valle'}),
        initialRoute: '/profile',
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Recorrido de bienvenida'));
    await tester.pumpAndSettle();
    expect(find.text('Recorrido de bienvenida').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Primera práctica conserva métodos, cola y avance', (
    tester,
  ) async {
    viewport(tester, const Size(384, 832), scale: 1.15);
    final preferences = await prefs();
    await tester.pumpWidget(
      MantraliaApp(preferences: preferences, initialRoute: '/first-practice'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Métodos de práctica ·'));
    await tester.pumpAndSettle();
    expect(find.text('Método Silva').hitTestable(), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Para después'));
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsNWidgets(3));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('Guardar avance y salir'));
    await tester.pumpAndSettle();
    expect(preferences.journeyCount('first_practice_seconds'), greaterThan(0));
    expect(find.text('Retomar').hitTestable(), findsOneWidget);
    noVerticalScroll(tester, 'Inicio con primera práctica pausada');
  });

  testWidgets('La cola del programa abre una sesión posterior', (tester) async {
    viewport(tester, const Size(384, 832), scale: 1.15);
    await tester.pumpWidget(
      MantraliaApp(
        preferences: await prefs(),
        initialRoute: '/program/deja/player',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lista de reproducción'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sostener la atención'));
    await tester.pumpAndSettle();
    expect(find.text('Sostener la atención').hitTestable(), findsOneWidget);
    noVerticalScroll(tester, 'Sesión elegida desde la cola');
  });

  testWidgets('La colección paginada abre la práctica real', (tester) async {
    viewport(tester, const Size(384, 832));
    await tester.pumpWidget(
      MantraliaApp(preferences: await prefs(), initialRoute: '/explore/moment'),
    );
    await tester.pumpAndSettle();
    noVerticalScroll(tester, 'Primera página');
    await tester.tap(find.byTooltip('Página siguiente'));
    await tester.pumpAndSettle();
    noVerticalScroll(tester, 'Segunda página');
    await tester.tap(find.text('Lo que te da vida'));
    await tester.pumpAndSettle();
    expect(find.text('Lo que te da vida'), findsWidgets);
    expect(find.text('Un momento para ti'), findsNothing);
  });

  testWidgets('Respiración respeta tiempos, pausa y registra al completar', (
    tester,
  ) async {
    viewport(tester, const Size(384, 832), scale: 1.15);
    final preferences = await prefs();
    await tester.pumpWidget(
      MantraliaApp(
        preferences: preferences,
        initialRoute: '/explore/breathing',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pausa con las nubes'));
    await tester.pumpAndSettle();
    noVerticalScroll(tester, 'Preparación de respiración');
    await tester.tap(find.text('Empezar a respirar · 5 min'));
    await tester.pumpAndSettle();
    noVerticalScroll(tester, 'Reproductor de respiración');
    expect(find.text('Inhala'), findsOneWidget);
    expect(find.text('Ciclo 1 de 30'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Exhala'), findsOneWidget);
    await tester.tap(find.byTooltip('Pausar'));
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Exhala'), findsOneWidget);
    expect(preferences.journeyCount('practices'), 0);
    await tester.tap(find.byTooltip('Reanudar'));
    await tester.pump(const Duration(minutes: 5));
    await tester.pumpAndSettle();
    expect(find.text('5 minutos de respiración').hitTestable(), findsOneWidget);
    expect(preferences.journeyCount('practices'), 1);
    noVerticalScroll(tester, 'Cierre de respiración');
  });

  testWidgets('Meditación usa la duración elegida y permite salir', (
    tester,
  ) async {
    viewport(tester, const Size(384, 832));
    final preferences = await prefs();
    await tester.pumpWidget(
      MantraliaApp(
        preferences: preferences,
        initialRoute: '/explore/meditations',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aquí y ahora'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('8 min'));
    await tester.pumpAndSettle();
    noVerticalScroll(tester, 'Preparación de meditación');
    await tester.tap(find.text('Empezar · 8 min'));
    await tester.pumpAndSettle();
    expect(find.text('−08:00'), findsOneWidget);
    noVerticalScroll(tester, 'Reproductor de meditación');
    await tester.tap(find.text('Terminar práctica'));
    await tester.pumpAndSettle();
    expect(find.text('SESIÓN FINALIZADA'), findsOneWidget);
    expect(preferences.journeyCount('practices'), 0);
  });
}
