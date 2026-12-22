import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/core/design.dart';
import 'package:mantralia/features/wellness/status_preview.dart';

import 'app_test.dart' show prefs, tapVisible;

void main() {
  setUpAll(() async {
    final font = FontLoader('Manrope');
    for (final weight in [400, 500, 600, 700, 800]) {
      font.addFont(rootBundle.load('assets/fonts/Manrope-$weight.ttf'));
    }
    await font.load();
  });

  Future<void> open(WidgetTester tester, String route) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(384, 832);
    const insets = FakeViewPadding(top: 32, bottom: 34);
    tester.view.padding = insets;
    tester.view.viewPadding = insets;
    tester.platformDispatcher.textScaleFactorTestValue = 1.15;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MantraliaApp(preferences: await prefs(), initialRoute: route),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Inicio abre Bienestar y filtra espacios por capacidad', (
    tester,
  ) async {
    await open(tester, '/home');
    await tapVisible(tester, find.text('Espacios y experiencias'));
    expect(find.text('Casa del Bosque').hitTestable(), findsOneWidget);
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .maxScrollExtent,
      lessThanOrEqualTo(.5),
    );
    await tapVisible(tester, find.text('Filtros'));
    for (var i = 0; i < 7; i++) {
      await tapVisible(tester, find.byTooltip('Añadir una persona'));
    }
    await tapVisible(tester, find.text('Ver espacios'));
    expect(find.text('Sala Jardín'), findsNothing);
    expect(find.text('Estudio Arcilla'), findsOneWidget);
    expect(find.text('Casa del Bosque'), findsOneWidget);
    await tapVisible(tester, find.text('Filtros (1)'));
    await tapVisible(tester, find.text(r'$25.00 USD'));
    await tapVisible(tester, find.text('Ver espacios'));
    expect(find.text('Estudio Arcilla'), findsNothing);
    await tapVisible(tester, find.text('Casa del Bosque'));
    final request = tester.widget<PrimaryAction>(
      find.widgetWithText(PrimaryAction, 'Solicitar sin pagar ahora'),
    );
    expect(request.onPressed, isNull);
    expect(find.textContaining('todavía no está habilitada'), findsOneWidget);
  });

  testWidgets(
    'El maestro lleva a su experiencia y la compra conserva el total',
    (tester) async {
      await open(tester, '/bienestar');
      await tapVisible(tester, find.text('Maestros'));
      await tapVisible(tester, find.text('Elena Ríos'));
      await tapVisible(tester, find.text('Baño de sonido'));
      await tapVisible(tester, find.byTooltip('Añadir una persona'));
      await tapVisible(
        tester,
        find.text(r'Revisar antes de pagar · $32.50 USD'),
      );
      expect(find.text('2 entradas'), findsOneWidget);
      expect(find.text(r'$16.25 USD por persona'), findsOneWidget);
      expect(find.text('Pago confirmado'), findsNothing);
      expect(
        find
            .text('Importe de muestra. Pago en línea deshabilitado.')
            .hitTestable(),
        findsOneWidget,
      );
      final payment = tester.widget<PrimaryAction>(
        find.widgetWithText(PrimaryAction, r'Pagar $32.50 USD'),
      );
      expect(payment.onPressed, isNull);
    },
  );

  testWidgets(
    'Mis reservas muestra el estado disponible y vuelve al catálogo',
    (tester) async {
      await open(tester, '/bienestar');
      await tapVisible(tester, find.text('Mis reservas'));
      expect(find.text('Reservas en línea'), findsOneWidget);
      await tapVisible(tester, find.text('Explorar espacios y experiencias'));
      expect(find.text('Sala Jardín'), findsOneWidget);
    },
  );

  testWidgets('Los estados de la maqueta son ejemplos sin transacción', (
    tester,
  ) async {
    for (final (state, title) in [
      (WellnessStatusSample.pending, 'Solicitud pendiente'),
      (WellnessStatusSample.approved, 'Horario aprobado'),
      (WellnessStatusSample.confirmed, 'Reserva confirmada'),
      (WellnessStatusSample.ticket, 'Entrada confirmada'),
    ]) {
      await tester.pumpWidget(MaterialApp(home: WellnessStatusPreview(state)));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(find.text('VISTA PREVIA · SIN TRANSACCIÓN'), findsOneWidget);
      if (state == WellnessStatusSample.approved) {
        expect(
          tester
              .widget<PrimaryAction>(
                find.widgetWithText(PrimaryAction, r'Pagar $20.00 USD'),
              )
              .onPressed,
          isNull,
        );
      }
    }
  });
}
