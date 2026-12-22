import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/core/mirror_days.dart';
import 'package:mantralia/core/preferences.dart';
import 'package:mantralia/features/journeys.dart';
import 'package:mantralia/features/ritual_page.dart';

import 'app_test.dart' show prefs, tapVisible;

Future<Preferences> start(WidgetTester t, String route) async {
  final p = await prefs();
  await t.pumpWidget(
    MantraliaApp(key: ValueKey(route), preferences: p, initialRoute: route),
  );
  await t.pumpAndSettle();
  return p;
}

extension JourneyTester on WidgetTester {
  Future<void> tapLabel(String text) => tapVisible(this, find.text(text).last);
  Future<void> write(String text, [int index = 0]) async {
    await enterText(find.byType(TextField).at(index), text);
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font = FontLoader('Manrope')
      ..addFont(rootBundle.load('assets/fonts/Manrope-400.ttf'));
    await font.load();
  });
  testWidgets(
    'Señales abre cada lectura y permite explorar sin hora ni guardar datos',
    (t) async {
      final p = await start(t, '/signals');
      for (final (label, target) in [
        ('Ciclo lunar', 'Llena'),
        ('Tránsitos', 'Una pregunta para hoy'),
        ('Casas astrales', 'Las casas'),
        ('Mapa natal', 'Lugar de nacimiento'),
      ]) {
        await t.tapLabel(label);
        expect(find.text(target), findsWidgets);
        if (label != 'Mapa natal') {
          await t.binding.handlePopRoute();
          await t.pumpAndSettle();
        }
      }
      await t.tapLabel('No sé mi hora de nacimiento');
      await t.tapLabel('Continuar sin hora');
      expect(find.text('Para conocer tu ascendente'), findsOneWidget);
      await t.tapLabel('Explorar sin hora exacta');
      expect(find.text('Piscis'), findsOneWidget);
      expect(p.journey.containsKey('astro_profile'), isFalse);
    },
  );
  testWidgets(
    'La pregunta del signo llega al diario y persiste tras recargar',
    (t) async {
      final p = await start(t, '/astro');
      await t.tapLabel('Signos y planetas');
      await t.tapLabel('Libra');
      await t.tapLabel('Escribir mi respuesta');
      expect(
        find.text('¿Cómo quiero escuchar antes de decidir?'),
        findsOneWidget,
      );
      await t.write('  Dar tiempo  ');
      await t.write('Llamar', 1);
      await t.tapLabel('Guardar mi reflexión');
      final e = notes(Preferences(p.storage), 'astro_entries').single;
      expect(e['reflection'], 'Dar tiempo');
      expect(e['action'], 'Llamar');
      expect(e['question'], '¿Cómo quiero escuchar antes de decidir?');
    },
  );
  testWidgets(
    'Luna usa la fase seleccionada y los vínculos admiten otro signo',
    (t) async {
      await start(t, '/astro/moon');
      await t.tapLabel('Creciente');
      await t.tapLabel('Escribir mi reflexión');
      expect(find.text('¿Qué hábito practicarás?'), findsOneWidget);
      await start(t, '/astro/bonds');
      await t.tapLabel('El otro signo');
      await t.tapLabel('Tauro');
      await t.tapLabel('Explorar nuestras preguntas');
      expect(find.text('¿Qué hábito me da estabilidad?'), findsOneWidget);
    },
  );
  testWidgets(
    'Afirmación personal valida, cuenta, deshace y separa favorita del diario',
    (t) async {
      final p = await start(t, '/affirmations');
      await t.tapLabel('Encontrar mi frase');
      await t.tapLabel('Mi versión personal');
      await t.tapLabel('Usar esta afirmación');
      expect(find.text('Falta escribir tu frase.'), findsOneWidget);
      await t.write('Tengo tiempo');
      await t.tapLabel('Usar esta afirmación');
      await t.tapLabel('Comenzar · 5 rondas');
      await t.tapLabel('Ya la repetí');
      await t.tapLabel('Deshacer');
      expect(find.text('0 de 5 repeticiones'), findsOneWidget);
      for (int i = 0; i < 5; i++) {
        await t.tapLabel('Ya la repetí');
      }
      await t.tapLabel('Continuar');
      await t.tapLabel('Guardar en mis favoritas');
      await t.tapLabel('Terminar sin registrar');
      expect(p.journey['favorite_phrases'], ['Tengo tiempo']);
      expect(p.journey['affirmation_entries'], isNull);
    },
  );
  testWidgets('Una petición vacía se corrige y se guarda con su compromiso', (
    t,
  ) async {
    final p = await start(t, '/wishes');
    await t.tapLabel('Prosperidad');
    await t.tapLabel('Revisar mi petición');
    expect(find.text('¿Qué quieres pedir?'), findsOneWidget);
    await t.write('Compartir ideas');
    await t.tapLabel('Preparar mi ritual');
    await t.tapLabel('Editar mi petición');
    expect(find.text('Compartir ideas'), findsOneWidget);
    await t.tapLabel('Revisar mi petición');
    await t.tapLabel('Empezar el ritual');
    await t.tapLabel('Elegir mi próximo paso');
    await t.tapLabel('Guardar petición y paso');
    expect(find.text('Escribe el paso que quieres dar.'), findsOneWidget);
    expect(notes(p, 'wish_entries'), isEmpty);
    await t.write('Hacer un boceto');
    await t.tapLabel('Empezar una tarea');
    expect(find.text('Abre un archivo o un cuaderno.'), findsOneWidget);
    await t.tapLabel('Volver a mi paso');
    expect(find.text('Hacer un boceto'), findsOneWidget);
    await t.tapLabel('Guardar sin recordatorio');
    final entry = notes(p, 'wish_entries').single;
    expect(entry['step'], 'Hacer un boceto');
    expect(entry.containsKey('time'), isFalse);
  });
  testWidgets('Pausa guiada se detiene, reinicia y guarda la respuesta', (
    t,
  ) async {
    final p = await start(t, '/pause/stress');
    await t.tapLabel('Comenzar · 3 min');
    await t.pump(const Duration(seconds: 5));
    await tapVisible(t, find.byTooltip('Pausar'));
    await t.pump(const Duration(seconds: 10));
    expect(find.text('02:55'), findsOneWidget);
    await tapVisible(t, find.byTooltip('Reiniciar'));
    expect(find.text('03:00'), findsNWidgets(2));
    await tapVisible(t, find.byTooltip('Continuar'));
    await t.pump(const Duration(minutes: 3));
    await t.pumpAndSettle();
    await t.tapLabel('Igual que antes');
    await t.tapLabel('Guardar en mi diario');
    expect(notes(p, 'pause_entries').single['answer'], 'Igual que antes');
  });
  testWidgets(
    'Tao conserva la nota y las acciones distinguen avance parcial y omisión',
    (t) async {
      final p = await start(t, '/tao');
      await t.tapLabel('Escuchar primero');
      await t.tapLabel('Elegir un paso para hoy');
      await t.write('Escuchar con paciencia');
      await t.tapLabel('Guardar en mi diario');
      expect(notes(p, 'tao_entries').single['note'], 'Escuchar con paciencia');
      final a = await start(t, '/actions');
      await t.tapLabel('Empezar una tarea');
      await t.tapLabel('Empezar mi paso');
      await t.tapLabel('Cambiar este paso');
      await t.write('Preparar una idea');
      await t.tapLabel('Empezar ahora');
      await t.tapLabel('Avancé una parte');
      await t.tapLabel('Guardar y volver a Hoy');
      await t.tapLabel('Simplificar mi paso');
      await t.tapLabel('Probar este paso');
      await t.tapLabel('Empezar ahora');
      await t.tapLabel('Volver sin guardar');
      final entry = notes(a, 'action_entries').single;
      expect(entry['task'], 'Preparar una idea');
      expect(entry['outcome'], 'Avancé una parte');
    },
  );
  testWidgets('Biblioteca de treinta días, cambio de hora circular y mandala', (
    t,
  ) async {
    expect(mirrorDays, hasLength(30));
    expect(mirrorDays.every((d) => d.messages.length == 24), isTrue);
    final p = await start(t, '/mirror/month');
    await t.tapLabel('30');
    await t.tapLabel('Explorar el día 30');
    while (find.text('23:23').evaluate().isEmpty) {
      final next = find.byWidgetPredicate(
        (widget) => widget is IconButton && widget.tooltip == 'Página siguiente',
      );
      expect(t.widget<IconButton>(next).onPressed, isNotNull);
      await tapVisible(t, next);
    }
    await t.tapLabel('23:23');
    await t.tapLabel('Hora →');
    expect(find.text('Punto final al día'), findsOneWidget);
    await t.tapLabel('Mi reflexión');
    await t.write('Descansar');
    await t.tapLabel('Comenzar mi mandala · 3 min');
    await t.tapLabel('Elegir mi próximo paso');
    await t.tapLabel('Guardar mi intención');
    final e = notes(p, 'mandala_entries').single;
    expect(e['day'], 30);
    expect(e['time'], '00:00');
    expect(e['intention'], 'Descansar');
  });
  testWidgets('Preferencias limitan los avisos y excluyen la madrugada', (
    t,
  ) async {
    final p = await start(t, '/mirror/reminders');
    await t.tapLabel('Cómo usar los atajos');
    await t.tapLabel('Entendido');
    await t.tapLabel('Horas para tus atajos');
    expect(find.text('06:06'), findsNothing);
    await t.tapLabel('11:11');
    await t.tapLabel('19:19');
    await t.tapLabel('22:22');
    await t.tapLabel('Guardar preferencias');
    expect(p.journey['mirror_reminders'], [11, 19]);
    expect(find.text('Los avisos no están disponibles.'), findsOneWidget);
    await t.tapLabel('Elegir mis horas');
    expect(find.text('11:11 · 19:19'), findsOneWidget);
    await t.tapLabel('Seguir sin avisos');
    expect(p.mirrorShortcuts, isEmpty);
  });
  testWidgets('El menú rápido abre la segunda hora guardada', (t) async {
    final p = await start(t, '/home');
    await p.saveJourney({
      'mirror_reminders': [7, 22],
    });
    await tapVisible(t, find.bySemanticsLabel('Acciones rápidas'));
    await t.tapLabel('07:07 · 22:22');
    await t.tapLabel('22:22');
    expect(find.text('¿Qué deseas hoy?'), findsOneWidget);
    expect(find.text('22:22'), findsOneWidget);
  });
  testWidgets('Abundancia recoge los tres agradecimientos', (t) async {
    final p = await start(t, '/gratitude');
    await t.tapLabel('Escribir · 3 min');
    await t.write('Ayuda');
    await t.write('Eva', 1);
    await t.write('Paseo', 2);
    await t.tapLabel('Guardar en mi diario');
    expect(notes(p, 'gratitude_entries').single['Una persona'], 'Eva');
  });
  testWidgets(
    'El perfil recupera las reflexiones por fecha sin mostrar campos vacíos',
    (t) async {
      final p = await start(t, '/profile');
      await t.tapLabel('Mis reflexiones');
      expect(find.textContaining('Aquí verás'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await p.saveJourney({
        'wish_entries': [
          {'at': '2026-10-01', 'wish': 'Compartir', 'time': '16:00'},
        ],
        'tao_entries': [
          {'at': '2026-12-02', 'note': 'Dar espacio'},
        ],
      });
      await t.tapLabel('Mis reflexiones');
      expect(
        t.getTopLeft(find.text('Dar espacio')).dy,
        lessThan(t.getTopLeft(find.text('Compartir\n16:00')).dy),
      );
    },
  );
  testWidgets(
    'Silva permite salir, guardar y repetir una sesión fuera de orden',
    (t) async {
      final p = await start(t, '/program/silva');
      await t.tapLabel('06 · Tu pantalla mental');
      expect(find.text('12:00'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(p.silvaCompleted, isEmpty);
      await t.tapLabel('06 · Tu pantalla mental');
      await t.tapLabel('Terminar y escribir');
      await t.write('La luz junto a la ventana');
      await t.tapLabel('Guardar y volver al programa');
      expect(find.textContaining('1 de 10 completadas'), findsOneWidget);
      await t.tapLabel('06 · Tu pantalla mental');
      await t.tapLabel('Terminar y escribir');
      await t.write('Descartar esta nota');
      await t.tapLabel('Continuar sin guardar la nota');
      final stored = Preferences(p.storage);
      expect(stored.silvaCompleted, {6});
      expect(stored.journeyCount('silva'), 1);
      expect(
        notes(stored, 'silva_entries').single['note'],
        'La luz junto a la ventana',
      );
    },
  );
  testWidgets(
    'Silva recupera el contador anterior y completa las diez sesiones',
    (t) async {
      final p = await start(t, '/silva/sessions');
      await p.saveJourney({'silva': 9});
      await t.pumpAndSettle();
      await t.tapLabel('10 · Integrar la visualización');
      await t.pump(const Duration(minutes: 12));
      await t.pumpAndSettle();
      await t.tapLabel('Continuar sin guardar la nota');
      expect(find.text('PROGRAMA COMPLETADO'), findsOneWidget);
      expect(p.silvaCompleted, hasLength(10));
      expect(p.journey['silva_entries'], isNull);
    },
  );
  testWidgets('La cola de Deja de ser tú conserva el día al escribir la nota', (
    t,
  ) async {
    final p = await start(t, '/program/deja/week');
    await t.tapLabel('Volver al presente');
    expect(find.text('18:00'), findsOneWidget);
    await t.tapLabel('Relajar el cuerpo');
    expect(find.text('12:00'), findsOneWidget);
    await t.tapLabel('Terminar y escribir');
    expect(find.textContaining('DÍA 4'), findsOneWidget);
    await t.write('Respirar con calma');
    await t.tapLabel('Guardar y volver al programa');
    expect(p.diaryNote(3), 'Respirar con calma');
    expect(p.journeyCount('deja'), 0);
  });
  testWidgets(
    'Mis planes conecta las categorías y las acciones rápidas en móvil pequeño',
    (t) async {
      t.view.physicalSize = const Size(320, 568);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await start(t, '/plans');
      await t.tapLabel('Categorías');
      expect(find.text('Prácticas guiadas'), findsOneWidget);
      await t.tapLabel('Método Silva');
      expect(find.text('Diez meditaciones'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tapVisible(t, find.byTooltip('Acciones rápidas'));
      await t.tapLabel('Petición al universo');
      expect(find.text('Elige un tema y escribe tu petición.'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.tapLabel('Activa tu\nhora espejo');
      expect(find.text('11:11'), findsOneWidget);
      expect(find.text('¿Qué deseas hoy?'), findsOneWidget);
    },
  );
  testWidgets('Rutas de prácticas con texto ampliado al doble y teclado', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    t.view.viewInsets = const FakeViewPadding(bottom: 210);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(t.view.reset);
    for (final route in journeyRoutes) {
      await start(t, route);
      expect(t.takeException(), isNull, reason: route);
    }
  });
}
