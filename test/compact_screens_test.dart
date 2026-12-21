import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mantralia/app.dart';

import 'app_test.dart' show prefs, tapVisible;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/fonts/Manrope-400.ttf'))).load();
  });

  void compact(WidgetTester t, {double scale = 1}) {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    t.view.padding = const FakeViewPadding(top: 26, bottom: 12);
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  }

  testWidgets(
    'Los paywalls mantienen planes y acción dentro del ancho disponible',
    (t) async {
      compact(t, scale: 2);
      for (final (route, action) in [
        ('/onboarding/paywall', 'Ver plan anual'),
        ('/paywall', 'Ver detalle del plan anual'),
        ('/paywall/anual', 'Consultar compra anual'),
        ('/paywall/anual-b', 'Ver detalle del plan anual'),
        ('/paywall/anual-b/detalle', 'Consultar compra anual'),
        ('/paywall/mensual', 'Consultar compra mensual'),
        ('/paywall/unico', 'Consultar pago único'),
        ('/paywall/regreso', 'Consultar oferta'),
      ]) {
        await t.pumpWidget(
          MantraliaApp(
            key: ValueKey(route),
            preferences: await prefs(),
            initialRoute: route,
          ),
        );
        await t.pumpAndSettle();
        final button = find.textContaining(action).last;
        await t.ensureVisible(button);
        await t.pumpAndSettle();
        final rect = t.getRect(button);
        expect(rect.left, greaterThanOrEqualTo(16), reason: route);
        expect(rect.right, lessThanOrEqualTo(304), reason: route);
        expect(t.takeException(), isNull, reason: route);
      }
    },
  );

  testWidgets('Prácticas pagina y cambia a sesiones sin hacer scroll', (
    t,
  ) async {
    compact(t);
    await t.pumpWidget(
      MantraliaApp(preferences: await prefs(), initialRoute: '/practices'),
    );
    await t.pumpAndSettle();
    final next = find.byTooltip('Página siguiente');
    expect(find.text('Tarot').hitTestable(), findsOneWidget);
    expect(next.hitTestable(), findsOneWidget);
    expect(
      t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .maxScrollExtent,
      0,
    );
    await t.tap(next);
    await t.pumpAndSettle();
    expect(find.text('Tarot'), findsNothing);
    await t.tap(find.text('Sesiones'));
    await t.pumpAndSettle();
    expect(find.text('Abrirse para recibir').hitTestable(), findsOneWidget);
    await tapVisible(t, find.text('Abrirse para recibir'));
    expect(find.text('Práctica en silencio'), findsOneWidget);
    expect(find.bySemanticsLabel('Pausar').hitTestable(), findsOneWidget);
    await tapVisible(t, find.bySemanticsLabel('Abrir lista de sesiones'));
    expect(find.byTooltip('Página siguiente').hitTestable(), findsOneWidget);
    expect(
      t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .maxScrollExtent,
      0,
    );
  });

  testWidgets('La rueda gira, se detiene y guarda solo al confirmar', (
    t,
  ) async {
    compact(t);
    final p = await prefs();
    await t.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/spin'));
    await t.pumpAndSettle();
    final rotation = find.byKey(const ValueKey('wheel-rotation'));
    final before = t.widget<Transform>(rotation).transform.clone();
    expect(find.text('Girar').hitTestable(), findsOneWidget);
    await t.tap(find.text('Girar'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(t.widget<Transform>(rotation).transform, isNot(before));
    expect(find.text('Girando'), findsOneWidget);
    expect(p.journey['mood'], isNull);
    await t.pumpAndSettle();
    expect(find.text('Neutro'), findsNothing);
    expect(find.text('Registrar cómo me siento').hitTestable(), findsOneWidget);
    await tapVisible(t, find.text('Registrar cómo me siento'));
    expect(p.journey['mood'], isA<String>());
    expect(p.journey['mood'], isNot('Neutro'));
  });

  testWidgets('Arrastrar la rueda selecciona el sector bajo el indicador', (
    t,
  ) async {
    compact(t);
    final p = await prefs();
    await t.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/spin'));
    await t.pumpAndSettle();
    final area = t.getRect(find.byKey(const ValueKey('emotional-wheel')));
    final center = area.center;
    final radius = area.width * .39;
    final gesture = await t.startGesture(center.translate(0, -radius));
    await gesture.moveTo(center.translate(radius * .3, -radius * .95));
    await t.pump();
    await gesture.moveTo(center.translate(radius, 0));
    await t.pump();
    await gesture.moveTo(center.translate(0, radius));
    await t.pump();
    await gesture.up();
    await t.pumpAndSettle();
    expect(find.text('Claridad'), findsOneWidget);
    expect(p.journey['mood'], isNull);
    await tapVisible(t, find.byTooltip('Elegir emoción'));
    await tapVisible(t, find.text('Gratitud'));
    await tapVisible(t, find.text('Registrar cómo me siento'));
    expect(p.journey['mood'], 'Gratitud');
  });
}
