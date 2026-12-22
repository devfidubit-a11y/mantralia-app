import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mantralia/app.dart';

import 'app_test.dart' show prefs, tapVisible;

void main() {
  testWidgets('Bienvenida abre la experiencia que anuncia cada tarjeta', (
    tester,
  ) async {
    final preferences = await prefs();
    for (final (route, action, screen) in [
      ('/welcome/umbral', 'Probar el ritual de las 11:11', '¿Qué deseas hoy?'),
      ('/welcome/intencion', 'Elegir mi afirmación', 'Elige un tema.'),
      ('/welcome/paisaje', 'Explorar meditaciones', 'Aquí y ahora'),
    ]) {
      await tester.pumpWidget(
        MantraliaApp(
          key: ValueKey(route),
          preferences: preferences,
          initialRoute: route,
        ),
      );
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text(action));
      expect(find.text(screen).hitTestable(), findsOneWidget, reason: route);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(action).hitTestable(), findsOneWidget, reason: route);
    }
  });

  testWidgets('Inicio y los métodos abren el ritual elegido', (tester) async {
    final preferences = await prefs();
    for (final (route, action, screen) in [
      ('/home', 'Escribir mi petición', 'Elige un tema y escribe tu petición.'),
      (
        '/requests',
        'Pide con claridad',
        'Elige un tema y escribe tu petición.',
      ),
      ('/requests', 'Suelta y confía', 'Cierre consciente'),
      ('/anxiety', 'Pausa con las nubes', 'Un ciclo de 10 segundos'),
      ('/chakras', 'Corazón', 'Corazón'),
      ('/lunar', 'Luna nueva', 'Luna nueva'),
    ]) {
      await tester.pumpWidget(
        MantraliaApp(
          key: ValueKey((route, action)),
          preferences: preferences,
          initialRoute: route,
        ),
      );
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text(action));
      expect(find.text(screen).hitTestable(), findsOneWidget, reason: action);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(action), findsWidgets, reason: action);
    }
  });

  testWidgets(
    'La cola conserva la sesión elegida y Atrás vuelve a la galería',
    (tester) async {
      await tester.pumpWidget(
        MantraliaApp(preferences: await prefs(), initialRoute: '/practices'),
      );
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Sesiones'));
      await tapVisible(tester, find.text('Abrirse para recibir').last);
      await tapVisible(
        tester,
        find.bySemanticsLabel('Abrir lista de sesiones').first,
      );
      await tapVisible(tester, find.text('Reconocer oportunidades'));
      expect(find.text('Reconocer oportunidades'), findsOneWidget);
      expect(find.text('Abrirse para recibir'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Rituales').hitTestable(), findsOneWidget);
    },
  );

  testWidgets('Personalización usa Atrás del sistema para volver un paso', (
    tester,
  ) async {
    await tester.pumpWidget(
      MantraliaApp(preferences: await prefs(), initialRoute: '/onboarding'),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Empezar'));
    await tapVisible(tester, find.text('Continuar'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('ÚLTIMOS 7 DÍAS').hitTestable(), findsOneWidget);
    await tapVisible(tester, find.bySemanticsLabel('Volver'));
    expect(find.text('¿Cómo llegas hoy?').hitTestable(), findsOneWidget);
  });

  testWidgets(
    'Oferta mensual conserva el plan escogido sin simular la compra',
    (tester) async {
      await tester.pumpWidget(
        MantraliaApp(preferences: await prefs(), initialRoute: '/subscription'),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('ANUAL ACTIVO'), findsNothing);
      await tapVisible(tester, find.text('MENSUAL'));
      await tapVisible(tester, find.text('Ver detalle mensual'));
      await tapVisible(tester, find.text('Consultar compra mensual'));
      expect(
        find.text('Las compras no están disponibles en esta versión.'),
        findsOneWidget,
      );
      expect(find.textContaining('Pago confirmado'), findsNothing);
    },
  );

  testWidgets('La tarjeta del plan conserva su práctica y duración', (
    tester,
  ) async {
    await tester.pumpWidget(
      MantraliaApp(preferences: await prefs(), initialRoute: '/checkin/plan'),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Respirar antes de responder'));
    expect(
      find.text('Respirar antes de responder').hitTestable(),
      findsOneWidget,
    );
    expect(find.text('Empezar · 7 min').hitTestable(), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Tu semana está lista'), findsOneWidget);
    expect(
      find.text('Respirar antes de responder').hitTestable(),
      findsOneWidget,
    );
  });
}
