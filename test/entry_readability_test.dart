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

  testWidgets('El texto ampliado conserva opciones y botones utilizables', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);

    final p = await prefs();
    for (final (route, option, action) in const [
      ('/welcome', 'Haz una pausa a tu ritmo.', 'Preparar mi práctica'),
      ('/onboarding', 'Descanso', 'Empezar'),
      ('/checkin/energy', 'Me cuesta empezar tareas pequeñas.', 'Continuar'),
      ('/checkin/patterns', 'Pensamientos acelerados', 'Continuar'),
      ('/checkin/support', 'Volver a una tarea a la vez.', 'Continuar'),
      ('/checkin/routine', 'Con más tiempo', 'Crear mi semana'),
      ('/checkin/plan', 'Tu semana está lista', 'Empezar la práctica de hoy'),
      ('/onboarding/story', 'Haz una pausa antes de seguir.', 'Continuar'),
    ]) {
      await t.pumpWidget(
        MantraliaApp(key: ValueKey(route), preferences: p, initialRoute: route),
      );
      await t.pumpAndSettle();
      await t.ensureVisible(find.text(option));
      await t.pumpAndSettle();
      expect(find.text(option).hitTestable(), findsOneWidget, reason: route);
      expect(find.text(action).hitTestable(), findsOneWidget, reason: route);
      expect(t.takeException(), isNull, reason: route);
    }
    await t.pumpWidget(
      MantraliaApp(
        key: const ValueKey('guardar'),
        preferences: p,
        initialRoute: '/checkin/routine',
      ),
    );
    await t.pumpAndSettle();
    await tapVisible(t, find.text('Con más tiempo'));
    expect(p.checkinMinutes, 15);
  });
}
