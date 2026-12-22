import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/features/opening_video/continue_overlay.dart';

import 'app_test.dart' show prefs;

void main() {
  testWidgets('Continuar queda en el centro con márgenes seguros asimétricos', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final continueButton = find.widgetWithText(FilledButton, 'Continuar');

    for (final (size, bars) in [
      (const Size(384, 832), const FakeViewPadding(top: 58, bottom: 24)),
      (const Size(432, 936), const FakeViewPadding(top: 24, bottom: 48)),
      (const Size(832, 384), const FakeViewPadding(left: 44, bottom: 24)),
    ]) {
      tester.view.physicalSize = size;
      tester.view.padding = bars;
      tester.view.viewPadding = bars;
      for (final status in [
        null,
        const CircularProgressIndicator(),
        const Text('El video no está disponible en este momento.'),
        OutlinedButton(
          onPressed: () {},
          child: const Text('Reproducir con sonido'),
        ),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: OpeningVideoContinueOverlay(
                onContinue: () {},
                status: status,
              ),
            ),
          ),
        );
        expect(
          tester.getCenter(continueButton),
          Offset(size.width / 2, size.height / 2),
        );
        expect(continueButton.hitTestable(), findsOneWidget);
        if (status != null) {
          expect(
            tester.getBottomLeft(find.byWidget(status)).dy,
            lessThan(tester.getTopLeft(continueButton).dy),
          );
        }
      }
    }
  });

  testWidgets('Continuar abre la bienvenida aun cuando el video no carga', (
    tester,
  ) async {
    await tester.pumpWidget(
      MantraliaApp(preferences: await prefs(), initialRoute: '/intro-video'),
    );
    await tester.pump();
    final button = find.widgetWithText(FilledButton, 'Continuar');
    expect(tester.getCenter(button), const Offset(400, 300));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Iniciar sesión', findRichText: true),
      findsWidgets,
    );
    expect(
      find.text('El video no está disponible en este momento.'),
      findsNothing,
    );
  });
}
