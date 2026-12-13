import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/core/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const profiles = [
    (
      'Android compacto',
      TargetPlatform.android,
      Size(320, 568),
      EdgeInsets.fromLTRB(0, 24, 0, 24),
    ),
    (
      'Android con recorte',
      TargetPlatform.android,
      Size(360, 800),
      EdgeInsets.fromLTRB(0, 32, 0, 48),
    ),
    (
      'Android horizontal',
      TargetPlatform.android,
      Size(800, 360),
      EdgeInsets.fromLTRB(36, 0, 0, 24),
    ),
    (
      'iPhone compacto',
      TargetPlatform.iOS,
      Size(375, 667),
      EdgeInsets.only(top: 20),
    ),
    (
      'iPhone con isla',
      TargetPlatform.iOS,
      Size(430, 932),
      EdgeInsets.fromLTRB(0, 62, 0, 34),
    ),
    (
      'iPhone horizontal',
      TargetPlatform.iOS,
      Size(932, 430),
      EdgeInsets.fromLTRB(59, 0, 59, 21),
    ),
  ];
  const routes = [
    ('/splash', 'landscape', 'Vuelve a ti.'),
    ('/splash/bruma', 'bruma', 'Lo posible empieza\ncon un paso.'),
    ('/splash/bosque', 'bosque', 'Lo que cuidas hoy\ncrece contigo.'),
    ('/welcome/1', 'seed', 'Descubrir las prácticas'),
    ('/welcome/2', 'notebook', 'Conocer la manifestación'),
    ('/welcome/3', 'threshold', 'Continuar'),
    ('/welcome/4', 'threshold', 'Empezar con 1 minuto'),
    ('/welcome/5', 'notebook', 'Meditar'),
  ];

  for (final (name, platform, size, safe) in profiles) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$name: bienvenida y splash con texto ×$scale', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        final padding = FakeViewPadding(
          left: safe.left,
          top: safe.top,
          right: safe.right,
          bottom: safe.bottom,
        );
        tester.view.padding = padding;
        tester.view.viewPadding = padding;
        debugDefaultTargetPlatformOverride = platform;
        try {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          SharedPreferences.setMockInitialValues({});
          final preferences = Preferences(
            await SharedPreferences.getInstance(),
          );
          final safeRect = safe.deflateRect(Offset.zero & size);

          for (final (route, image, label) in routes) {
            await tester.pumpWidget(
              Theme(
                data: ThemeData(platform: platform),
                child: MantraliaApp(
                  key: UniqueKey(),
                  preferences: preferences,
                  initialRoute: route,
                ),
              ),
            );
            await tester.pumpAndSettle();
            final hero = tester.widget<Image>(find.byType(Image).first);
            expect(hero.image, AssetImage('assets/images/welcome-$image.webp'));
            final target = route.startsWith('/splash')
                ? find.text(label)
                : route == '/welcome/5'
                ? find.widgetWithText(ListTile, label)
                : find.widgetWithText(FilledButton, label);
            expect(target, findsOneWidget, reason: route);
            if (!route.startsWith('/splash')) {
              final skip = find.widgetWithText(TextButton, 'Ir a Hoy');
              expect(skip, findsOneWidget, reason: route);
              final exit = tester.getRect(skip);
              final brand = tester.getRect(find.text('mantralia'));
              expect(exit.overlaps(brand), isFalse, reason: route);
              expect(exit.center.dx, greaterThan(brand.center.dx));
              final lockup = tester.getRect(
                find
                    .ancestor(
                      of: find.text('mantralia'),
                      matching: find.byWidgetPredicate((w) => w is Container),
                    )
                    .last,
              );
              // The bar is inset by the safe area, so compare against the
              // header itself rather than the raw screen width.
              final bar = tester.getRect(
                find
                    .ancestor(
                      of: find.text('mantralia'),
                      matching: find.byType(Stack),
                    )
                    .first,
              );
              expect(
                lockup.center.dx,
                closeTo(bar.center.dx, 1),
                reason: '$route: marca descentrada',
              );
              expect(safeRect.contains(exit.topLeft), isTrue);
              expect(safeRect.contains(exit.bottomRight), isTrue);
              expect(exit.height, greaterThanOrEqualTo(44));
              expect(exit.top, lessThan(size.height), reason: route);
              expect(exit.right, lessThanOrEqualTo(size.width), reason: route);
              expect(exit.left, greaterThanOrEqualTo(0), reason: route);
              final primary = find.byType(FilledButton);
              if (primary.evaluate().isNotEmpty) {
                expect(
                  exit.overlaps(tester.getRect(primary.first)),
                  isFalse,
                  reason: '$route: salida sobre la acción principal',
                );
              }
              final back = find.byTooltip('Volver');
              if (back.evaluate().isNotEmpty) {
                expect(exit.overlaps(tester.getRect(back)), isFalse);
              }
              expect(
                safeRect.contains(tester.getCenter(skip)),
                isTrue,
                reason: route,
              );
              expect(skip.hitTestable(), findsOneWidget, reason: route);
            }
            await tester.ensureVisible(target);
            await tester.pumpAndSettle();
            final bounds = tester.getRect(target);
            expect(
              safeRect.contains(bounds.center),
              isTrue,
              reason: '$route: acción fuera del área segura',
            );
            if (!route.startsWith('/splash')) {
              expect(bounds.height, greaterThanOrEqualTo(48), reason: route);
              expect(target.hitTestable(), findsOneWidget, reason: route);
            }
            expect(tester.takeException(), isNull, reason: route);
          }
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });
    }
  }
}
