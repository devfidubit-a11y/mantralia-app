import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/features/journeys.dart';
import 'package:mantralia/core/auth_service.dart';
import 'package:mantralia/core/content.dart';
import 'package:mantralia/core/design.dart';
import 'package:mantralia/core/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Preferences> prefs([Map<String, Object> seed = const {}]) async {
  SharedPreferences.setMockInitialValues(seed);
  return Preferences(await SharedPreferences.getInstance(), withDefaultAlarm: false);
}

Future<void> tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

const routes = [
  ...journeyRoutes,
  '/welcome',
  '/onboarding',
  '/first-practice',
  '/first-practice/session',
  '/first-practice/completed',
  '/onboarding/oferta',
  '/paywall/anual-a',
  '/login',
  '/register',
  '/recover',
  '/recover/check',
  '/recover/new-password',
  '/recover/confirm',
  '/recover/expired',
  '/home',
  '/practices',
  '/signals',
  '/alarms',
  '/profile',
  '/player',
  '/queue',
  '/spin',
  '/plans',
  '/tarot',
  '/tarot/question',
  '/tarot/card',
  '/tarot/reflect',
  '/codes',
  '/codes/setup',
  '/codes/count',
  '/codes/integrate',
  '/mirror',
  '/mirror/affirmations',
  '/chakras',
  '/frequencies',
  '/lunar',
  '/silva',
  '/silva/visual',
  '/alarm/new',
  '/subscription',
  '/language',
  '/paywall',
  '/paywall/anual',
  '/paywall/anual-b',
  '/paywall/anual-b/detalle',
  '/paywall/mensual',
  '/paywall/unico',
  '/paywall/regreso',
  '/programs',
  '/program/deja',
  '/program/deja/week',
  '/program/silva',
  '/programs/deja/intro',
  '/programs/silva/intro',
  '/onboarding/priorities',
  '/onboarding/duration',
  '/onboarding/mood',
  '/onboarding/story',
  '/onboarding/intention',
  '/onboarding/clarity',
  '/onboarding/purpose',
  '/onboarding/practice',
  '/onboarding/pause',
  '/onboarding/reminder',
  '/onboarding/paywall',
  '/onboarding/premium',
  '/onboarding/ready',
  '/explore/moment',
  '/explore/breathing',
  '/explore/meditations',
  '/immersive/prepare',
  '/immersive/player',
  '/immersive/close',
  '/silva/journey',
  '/silva/sessions',
  '/checkin',
  '/checkin/energy',
  '/checkin/patterns',
  '/checkin/support',
  '/checkin/routine',
  '/checkin/plan',
  '/requests',
  '/anxiety',
  '/diary',
  '/program/deja/completed',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    // Use the app's font metrics instead of the square Ahem test glyphs.
    final manrope = FontLoader('Manrope');
    for (final weight in [400, 500, 600, 700, 800]) {
      manrope.addFont(rootBundle.load('assets/fonts/Manrope-$weight.ttf'));
    }
    await manrope.load();
  });

  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(440, 956),
    const Size(932, 430),
  ]) {
    testWidgets('Todas las pantallas caben en ${size.width}×${size.height}', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final errors = <String, Object>{};
      for (final route in routes) {
        final p = await prefs();
        await tester.pumpWidget(MantraliaApp(key: ValueKey(route), preferences: p, initialRoute: route));
        await tester.pump(const Duration(milliseconds: 300));
        final error = tester.takeException();
        if (error != null) errors[route] = error;
        expect(find.byType(Scaffold), findsWidgets, reason: route);
      }
      expect(errors, isEmpty);
    });
  }

  testWidgets('Splash avanza a welcome y bosque a spin', (tester) async {
    final p = await prefs();
    await tester.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/splash'));
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();
    expect(find.text('El video no está disponible en este momento.'), findsOneWidget);
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('Haz una pausa a tu ritmo.'), findsOneWidget);
    expect(find.text('Observa'), findsWidgets);
    await tapVisible(tester, find.text('Preparar mi práctica'));
    expect(find.text('¿Cómo llegas hoy?'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/splash/bosque'));
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('¿Cómo estás hoy?'), findsWidgets);
  });

  testWidgets('Perfil vuelve a abrir Splash y Onboarding con una sesión existente', (tester) async {
    final p = await prefs({'welcomeSeen': true, 'onboardingDone': true});
    await tester.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/profile'));
    final intro = find.text('Recorrido de bienvenida');
    await tester.ensureVisible(intro);
    await tester.pumpAndSettle();
    await tester.tap(intro);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Date un momento para respirar.'), findsOneWidget);
    await tapVisible(tester, find.text('Continuar'));
    await tapVisible(tester, find.text('Continuar'));
    await tapVisible(tester, find.text('Preparar mi práctica'));
    expect(find.text('¿Cómo llegas hoy?'), findsOneWidget);
    expect(p.onboardingDone, isTrue);
    expect(p.welcomeSeen, isTrue);
  });

  testWidgets('Bienvenida muestra 4 variantes y abre Personalización', (
    tester,
  ) async {
    final p = await prefs();
    await tester.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/welcome'));
    await tester.pumpAndSettle();
    expect(find.text('Haz una pausa a tu ritmo.'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('Una pausa a las 11:11.'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('Una frase para hoy.'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('Respira sin prisa.'), findsOneWidget);
    await tapVisible(tester, find.text('Explorar meditaciones'));
    expect(find.text('Aquí y ahora'), findsOneWidget);
  });

  testWidgets('Arranque en frío enlaza lanzamiento, video y primera práctica', (tester) async {
    final p = await prefs();
    await tester.pumpWidget(MantraliaApp(preferences: p));
    expect(find.text('Vuelve a ti.'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1450));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('PREPARANDO TU PAUSA'), findsWidgets);
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('Haz una pausa a tu ritmo.'), findsOneWidget);
    await tapVisible(tester, find.text('Preparar mi práctica'));
    expect(find.text('¿Cómo llegas hoy?'), findsOneWidget);
    await tapVisible(tester, find.text('Empezar'));
    for (var i = 0; i < 3; i++) {
      await tapVisible(tester, find.text('Continuar'));
    }
    await tapVisible(tester, find.text('Crear mi semana'));
    expect(find.text('Tu primera semana está lista'), findsOneWidget);
    await tapVisible(tester, find.text('Empezar la práctica de hoy'));
    expect(find.text('Volver a una sola cosa'), findsOneWidget);
    expect(find.text('Guardar avance y salir'), findsOneWidget);
    expect(p.onboardingDone, isTrue);
    expect(p.journey['first_practice_day'], isNull);
  });

  testWidgets('Las cuatro opciones de estado se alcanzan en un viewport bajo', (tester) async {
    tester.view.physicalSize = const Size(540, 440);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final p = await prefs();
    await tester.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/onboarding'));
    await tester.pumpAndSettle();
    for (final mood in ['Calma', 'Energía', 'Enfoque', 'Descanso']) {
      expect(find.text(mood).hitTestable(), findsOneWidget, reason: mood);
    }
    await tester.tap(find.text('Descanso'));
    await tester.pumpAndSettle();
    expect(p.checkinMood, 'Descanso');
  });

  testWidgets('Una práctica pausada se puede retomar al volver a Inicio', (tester) async {
    final p = await prefs({
      'onboardingDone': true,
      'journey': jsonEncode({'first_practice_start': DateTime.now().toIso8601String()}),
    });
    await tester.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/home'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Empezar'));
    await tester.pump(const Duration(seconds: 5));
    await tapVisible(tester, find.text('Guardar avance y salir'));
    expect(p.journeyCount('first_practice_seconds'), greaterThanOrEqualTo(5));
    expect(find.text('Retomar'), findsOneWidget);

    final reopened = Preferences(p.storage);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MantraliaApp(preferences: reopened));
    await tester.pumpAndSettle();
    expect(find.text('Tu práctica quedó en pausa'), findsOneWidget);
    await tapVisible(tester, find.text('Retomar'));
    expect(find.text('Para después'), findsOneWidget);
    final elapsed = reopened.journeyCount('first_practice_seconds');
    expect(find.text('${elapsed ~/ 60}:${(elapsed % 60).toString().padLeft(2, '0')}'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Paywall del onboarding: Ahora no lleva al ritual listo', (
    tester,
  ) async {
    final p = await prefs();
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/onboarding/paywall'),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Ahora no'));
    expect(find.text('Tu ritual está listo.'), findsOneWidget);
  });

  testWidgets('Tema Dark celestial: fondo #101819 e ink #F7F5F2', (tester) async {
    final p = await prefs();
    await tester.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/home'));
    await tester.pumpAndSettle();
    final theme = Theme.of(tester.element(find.byType(Scaffold).first));
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, M3.bg);
    expect(M3.bg, const Color(0xFF101819));
    expect(M3.ink, const Color(0xFFF7F5F2));
  });

  testWidgets('Onboarding: prioridades, duración y ánimo navegan en orden', (
    tester,
  ) async {
    final p = await prefs();
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/onboarding/priorities'),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Trabajo'));
    await tapVisible(tester, find.text('Estrés y ansiedad'));
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('¿Cuánto tiempo tienes?'), findsOneWidget);

    await tapVisible(tester, find.text('10 minutos'));
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('¿Cómo está tu energía?'), findsOneWidget);
    expect(p.priorities, contains('Estrés y ansiedad'));
    expect(p.minutes, 10);

    await tapVisible(tester, find.text('Muchos pensamientos'));
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('¿Quieres un recordatorio?'), findsOneWidget);
    expect(p.energy, 'Muchos pensamientos');
    expect(p.welcomeSeen, isTrue);
  });

  testWidgets('Prioridades limitan a tres y guardan', (tester) async {
    final p = await prefs();
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/onboarding/priorities'),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Estrés y ansiedad'));
    expect(find.text('Puedes elegir hasta tres prioridades.'), findsOneWidget);
    expect(find.text('Abundancia · Salud y vitalidad · Trabajo'), findsOneWidget);
  });

  testWidgets('Historia avanza y respeta el índice', (tester) async {
    final p = await prefs();
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/onboarding/story'),
    );
    await tester.pumpAndSettle();
    expect(find.text('01 · RECONOCE'), findsOneWidget);
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('02 · ESCUCHA'), findsOneWidget);
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('03 · ELIGE'), findsOneWidget);
  });

  testWidgets('Suscripción y paywall cambian de plan', (tester) async {
    final p = await prefs();
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/paywall'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Hoy pagas \$49.99 USD'), findsWidgets);
    await tapVisible(tester, find.text('Mensual'));
    expect(find.textContaining('Hoy pagas \$9.99 USD'), findsOneWidget);
    await tapVisible(tester, find.textContaining('Ver pago único'));
    expect(find.text('Para siempre'), findsOneWidget);
    expect(find.textContaining('Hoy pagas \$129.99 USD'), findsOneWidget);
    await tapVisible(tester, find.text('Ver planes de suscripción'));
    expect(find.textContaining('Hoy pagas \$9.99 USD'), findsOneWidget);
  });

  testWidgets('Alarma nueva guarda hora, días y voz', (tester) async {
    final p = await prefs();
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/alarm/new'),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.bySemanticsLabel('Subir Hora'));
    await tapVisible(tester, find.text('Clara'));
    await tapVisible(tester, find.text('Guardar alarma'));
    expect(p.alarms, hasLength(1));
    expect(p.alarms.first.hour, 7);
    expect(p.alarms.first.voice, 'Clara');
  });

  testWidgets('Hora espejo se activa y desactiva y persiste', (tester) async {
    final p = await prefs();
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/mirror/affirmations'),
    );
    await tester.pumpAndSettle();
    expect(p.mirrorActive, contains('11:11'));
    await tapVisible(tester, find.text('Activo'));
    expect(p.mirrorActive, isNot(contains('11:11')));
    expect(p.storage.getStringList('mirrorActive'), isNot(contains('11:11')));
  });

  testWidgets('Escena Silva se guarda y avanza en el programa', (tester) async {
    final p = await prefs();
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/silva/visual'),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Camino tranquilo bajo la lluvia.');
    await tapVisible(tester, find.text('Guardar y empezar · 12 min'));
    expect(p.silvaScene, 'Camino tranquilo bajo la lluvia.');
    expect(p.silvaCompleted, isEmpty);
    expect(find.text('Lista de reproducción'), findsWidgets);
    await tapVisible(tester, find.text('Terminar y escribir'));
    await tapVisible(tester, find.text('Continuar sin guardar la nota').first);
    expect(p.silvaCompleted, {6});
  });

  testWidgets('Continuar Deja de ser tú abre la práctica antes de registrarla', (tester) async {
    final p = await prefs({'journey': jsonEncode({'deja': 9, 'dejaStreak': 2})});
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/program/deja'),
    );
    await tester.pumpAndSettle();
    expect(find.text('9 de 28 prácticas completadas'), findsOneWidget);
    expect(find.text('Semana 2 · Día 3'), findsOneWidget);
    await tapVisible(tester, find.textContaining('Continuar ·'));
    expect(find.text('Notar la tensión').hitTestable(), findsWidgets);
    expect(find.text('15:00'), findsOneWidget);
    expect(p.journeyCount('deja'), 9);
    await tapVisible(tester, find.text('Terminar y escribir'));
    expect(find.text('Notar la tensión'), findsOneWidget);
    expect(p.journeyCount('deja'), 9);
    await tapVisible(tester, find.text('Continuar sin guardar la nota'));
    expect(p.journeyCount('deja'), 10);
    expect(find.textContaining('Continuar · Escuchar el diálogo interno'), findsOneWidget);
  });

  testWidgets('Perfil usa el nombre guardado y el idioma cambia', (tester) async {
    final p = await prefs({'name': 'Luna García'});
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/profile'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Luna García'), findsWidgets);
    await tester.ensureVisible(find.text('Idioma'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Idioma'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Português (Brasil)'));
    expect(p.language, 'pt');
  });

  testWidgets('Registro exige verificación del servidor antes de entrar', (tester) async {
    final p = await prefs();
    final requests = <String>[];
    var approved = false;
    final auth = AuthService(
      baseUrl: 'https://auth.example/api',
      clientFactory: () => MockClient((request) async {
        final path = request.url.path;
        requests.add(path);
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (path == '/api/register') {
          expect(body['email'], 'persona@example.com');
          return http.Response('{"verified":false,"ticket":"t673"}', 201);
        }
        if (path == '/api/verification/resend') {
          return http.Response('{}', 200);
        }
        expect(body['ticket'], 't673');
        return http.Response(
          approved
              ? '{"verified":true,"sessionToken":"ok"}'
              : '{"verified":false}',
          200,
        );
      }),
    );
    await tester.pumpWidget(
      MantraliaApp(preferences: p, authService: auth, initialRoute: '/register'),
    );
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Luna');
    await tester.enterText(fields.at(1), 'persona@example.com');
    await tester.enterText(fields.at(2), 'clave segura');
    await tapVisible(tester, find.text('Crear mi cuenta'));
    expect(find.text('Revisa tu correo'), findsOneWidget);
    expect(auth.sessionToken, isNull);
    await tapVisible(tester, find.text('Comprobar mi correo'));
    expect(auth.sessionToken, isNull);
    expect(requests.length, 2);
    approved = true;
    await tapVisible(tester, find.text('Comprobar mi correo'));
    expect(auth.sessionToken, 'ok');
    expect(find.textContaining('Hola, Luna'), findsOneWidget);
    expect(p.welcomeSeen, isTrue);
  });

  testWidgets('Acceso no simula sesión sin servidor', (tester) async {
    final p = await prefs();
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/login'),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'persona@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'clave');
    await tapVisible(tester, find.text('Iniciar sesión'));
    expect(find.textContaining('servicio de acceso no está disponible'), findsOneWidget);
    expect(p.welcomeSeen, isFalse);
  });

  testWidgets('Check-in de meditación diaria: 6 pasos guardan y crean la semana', (
    tester,
  ) async {
    final p = await prefs();
    await tester.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/checkin'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cómo llegas hoy?'), findsOneWidget);
    await tapVisible(tester, find.text('Enfoque'));
    await tapVisible(tester, find.text('Empezar'));
    expect(find.text('ÚLTIMOS 7 DÍAS'), findsOneWidget);
    await tapVisible(tester, find.text('Alta'));
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('LO QUE TE INTERRUMPE'), findsOneWidget);
    await tapVisible(tester, find.text('Pensamientos acelerados'));
    await tapVisible(tester, find.text('Tensión corporal'));
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('TU PRIORIDAD'), findsOneWidget);
    await tapVisible(tester, find.text('Preparar el descanso'));
    await tapVisible(tester, find.text('Continuar'));
    expect(find.text('TU RUTINA'), findsOneWidget);
    await tapVisible(tester, find.text('Con más tiempo'));
    await tester.ensureVisible(find.text('Antes de dormir'));
    await tapVisible(tester, find.text('Antes de dormir'));
    await tapVisible(tester, find.text('Crear mi semana'));
    expect(find.text('Tu semana está lista'), findsOneWidget);
    expect(find.textContaining('PRIORIDAD · PREPARAR EL DESCANSO'), findsOneWidget);
    expect(p.checkinMood, 'Enfoque');
    expect(p.checkinEnergy, 'Alta');
    expect(p.checkinPatterns, contains('Tensión corporal'));
    expect(p.checkinMinutes, 15);
    expect(p.checkinMoment, 'Antes de dormir');
    await tapVisible(tester, find.text('Empezar la práctica de hoy'));
    expect(find.text('Bajar el ritmo del día'), findsOneWidget);
    expect(find.text('Práctica en silencio · 15 min'), findsOneWidget);
  });

  testWidgets('El diario independiente edita la nota sin incrementar el recorrido', (
    tester,
  ) async {
    final p = await prefs({'journey': jsonEncode({'deja': 2, 'dejaStreak': 1})});
    await tester.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/diary'));
    await tester.pumpAndSettle();
    expect(find.text('MI DIARIO'), findsOneWidget);
    expect(find.text('¿Qué notaste al hacer una pausa?'), findsOneWidget);
    expect(find.text('2 de 28 prácticas'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Solté los hombros al respirar.');
    await tapVisible(tester, find.text('Guardar y salir'));
    expect(p.journeyCount('deja'), 2);
    expect(p.diaryNote(1), 'Solté los hombros al respirar.');
  });

  testWidgets('Peticiones al universo y Ansiedad abren sus rituales', (
    tester,
  ) async {
    final p = await prefs();
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/requests'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Peticiones al universo'), findsOneWidget);
    expect(find.text('3 rituales de intención'), findsOneWidget);
    expect(find.text('Pide con claridad'), findsOneWidget);
    await tapVisible(tester, find.text('Pide con claridad'));
    expect(find.text('Elige un tema y escribe tu petición.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/anxiety'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ansiedad y estrés'), findsOneWidget);
    expect(find.text('3 pausas de regulación'), findsOneWidget);
    expect(find.text('Volver al presente'), findsOneWidget);
  });

  testWidgets('Programa completado muestra 28 de 28 prácticas', (tester) async {
    final p = await prefs({'journey': jsonEncode({'deja': 28})});
    await tester.pumpWidget(
      MantraliaApp(preferences: p, initialRoute: '/program/deja/completed'),
    );
    await tester.pumpAndSettle();
    expect(find.text('PROGRAMA COMPLETADO'), findsOneWidget);
    expect(find.text('28 de 28 prácticas'), findsOneWidget);
  });

  testWidgets('Tarot conserva la pregunta y guarda una sola nota al cerrar', (tester) async {
    final p = await prefs({'journey': jsonEncode({'activeDays': 4})});
    await tester.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/practices'));
    await tapVisible(tester, find.text('Tarot'));
    await tapVisible(tester, find.text('Comenzar mi lectura'));
    await tapVisible(tester, find.text('Cambiar mi pregunta'));
    const question = '¿Qué decisión pide claridad?';
    await tapVisible(tester, find.text(question));
    await tapVisible(tester, find.text('Descubrir mi carta · 5 min'));
    expect(find.text(question), findsOneWidget);
    await tapVisible(tester, find.text('Escribir mi reflexión'));
    await tester.enterText(find.byType(TextFormField), 'Esperar hasta mañana');
    await tapVisible(tester, find.text('Guardar en mi diario'));
    expect(find.text('Comenzar mi lectura'), findsOneWidget);
    final saved = Preferences(p.storage, withDefaultAlarm: false);
    expect(saved.journey['tarot_entries'], hasLength(1));
    expect(saved.journey['activeDays'], 4);
    await tapVisible(tester, find.text('Mi diario'));
    expect(find.text('Esperar hasta mañana'), findsOneWidget);
  });

  testWidgets('Señales pasa la secuencia al contador, limita, deshace y permite omitir', (tester) async {
    final p = await prefs();
    await tester.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/signals'));
    await tapVisible(tester, find.text('Códigos'));
    await tapVisible(tester, find.text('111 · 528 Hz'));
    expect(find.text('111'), findsOneWidget);
    await tapVisible(tester, find.text('45 repeticiones'));
    await tapVisible(tester, find.text('9 repeticiones'));
    await tapVisible(tester, find.text('Comenzar · 9 repeticiones'));
    expect(find.text('111'), findsOneWidget);
    for (var i = 0; i < 10; i++) {
      await tapVisible(tester, find.text('DE 9 REPETICIONES'));
    }
    expect(find.text('9'), findsOneWidget);
    await tapVisible(tester, find.text('Deshacer repetición'));
    expect(find.text('8'), findsOneWidget);
    await tapVisible(tester, find.text('Elegir mi próximo paso'));
    await tester.enterText(find.byType(TextFormField), 'No guardar');
    await tapVisible(tester, find.text('Terminar sin registrar'));
    expect(p.storage.getString('journey'), isNull);
    expect(find.text('Códigos'), findsOneWidget);
  });

  testWidgets('Códigos guarda la intención editada y el progreso real sin nota', (tester) async {
    final p = await prefs();
    await tester.pumpWidget(MantraliaApp(preferences: p, initialRoute: '/practices'));
    await tapVisible(tester, find.text('Códigos sagrados'));
    await tapVisible(tester, find.text('Elegir mi intención'));
    await tapVisible(tester, find.text('Mi intención'));
    await tester.enterText(find.byType(TextFormField), 'Tener paciencia');
    await tapVisible(tester, find.text('Aplicar'));
    await tapVisible(tester, find.text('Comenzar · 45 repeticiones'));
    expect(find.text('Tu intención: Tener paciencia'), findsOneWidget);
    await tapVisible(tester, find.text('DE 45 REPETICIONES'));
    await tapVisible(tester, find.text('Elegir mi próximo paso'));
    await tester.enterText(find.byType(TextFormField), 'Descartar borrador');
    await tapVisible(tester, find.text('Sin una idea que anotar'));
    await tapVisible(tester, find.text('Guardar en mi diario'));
    final entry = (p.journey['codes_entries'] as List).single;
    expect(entry['summary'], contains('1 de 45'));
    expect(entry['summary'], contains('Tener paciencia'));
    expect(entry['note'], isNull);
    expect(find.text('Elegir mi intención'), findsOneWidget);
  });

  testWidgets('Power: content contiene 24 horas espejo y 7 chakras', (tester) async {
    expect(mirrorHours, hasLength(24));
    expect(mirrorHours.first.time, '00:00');
    expect(mirrorHours.last.time, '23:23');
    expect(chakraRoutes, hasLength(7));
    expect(dispensaWeeks, hasLength(4));
    expect(dispensaWeeks.every((w) => w.days.length == 7), isTrue);
    expect(silvaSessions, hasLength(10));
    expect(practices.length, greaterThanOrEqualTo(9));
  });
}
