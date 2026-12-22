import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/preferences.dart';
import 'ritual_page.dart';

const _signs = [
  (
    'Aries',
    'Iniciar',
    'Fuego',
    '¿Qué quiero comenzar sin esperar a sentirme listo?',
  ),
  ('Tauro', 'Sostener', 'Tierra', '¿Qué hábito me da estabilidad?'),
  ('Géminis', 'Comunicar', 'Aire', '¿Qué pregunta quiero hacer?'),
  ('Cáncer', 'Cuidar', 'Agua', '¿Qué necesito para sentirme en casa?'),
  ('Leo', 'Expresar', 'Fuego', '¿Qué me gustaría compartir?'),
  ('Virgo', 'Ordenar', 'Tierra', '¿Qué puedo simplificar hoy?'),
  ('Libra', 'Escuchar', 'Aire', '¿Cómo quiero escuchar antes de decidir?'),
  ('Escorpio', 'Transformar', 'Agua', '¿Qué quiero dejar atrás?'),
  ('Sagitario', 'Explorar', 'Fuego', '¿Qué me gustaría aprender?'),
  (
    'Capricornio',
    'Construir',
    'Tierra',
    '¿A qué proyecto quiero dedicar tiempo?',
  ),
  ('Acuario', 'Imaginar', 'Aire', '¿Qué haría de otra manera?'),
  ('Piscis', 'Sentir', 'Agua', '¿Qué emoción necesita espacio?'),
];
const _phases = [
  ('Nueva', '¿Qué quieres empezar?'),
  ('Creciente', '¿Qué hábito practicarás?'),
  ('Llena', '¿Qué has hecho hoy?'),
  ('Menguante', '¿Qué puedes posponer?'),
];
const _planets = [
  ('Sol', 'Identidad y expresión', '¿Cómo te expresas?'),
  ('Luna', 'Necesidad y cuidado', '¿Qué te da seguridad?'),
  ('Mercurio', 'Ideas y comunicación', '¿Qué quieres decir?'),
  ('Venus', 'Afecto y valoración', '¿Qué valoras de tus vínculos?'),
  ('Marte', 'Deseo y acción', '¿Qué te mueve a actuar?'),
  ('Júpiter', 'Expansión', '¿Qué posibilidad te ilusiona?'),
  ('Saturno', 'Límites', '¿Qué límite quieres cuidar?'),
  ('Urano', 'Cambio', '¿Qué rutina cambiarías?'),
  ('Neptuno', 'Imaginación', '¿Qué te inspira?'),
  ('Plutón', 'Transformación', '¿Qué etapa estás cerrando?'),
];
const _learn = [
  (
    'Los signos',
    '12 lenguajes simbólicos',
    'Cada signo propone una forma de observar tus experiencias.',
  ),
  (
    'Los planetas',
    'Qué representa cada uno',
    'Se usan como símbolos para hablar de necesidades, ideas y acciones.',
  ),
  (
    'Las casas',
    'Ámbitos de experiencia',
    'Las doce casas representan ámbitos como el hogar, los vínculos o el trabajo. Para ubicarlas hace falta la hora de nacimiento.',
  ),
  (
    'Los aspectos',
    'Relaciones entre posiciones',
    'Son los ángulos entre dos posiciones en una carta.',
  ),
  (
    'Fuentes y límites',
    'Aprender con contexto',
    'Esta guía usa símbolos de la tradición astrológica occidental como preguntas de reflexión. No calcula posiciones ni predice acontecimientos.',
  ),
];

class Astrology extends StatefulWidget {
  const Astrology(this.preferences, this.page, this.argument, {super.key});
  final Preferences preferences;
  final String page;
  final Object? argument;
  @override
  State<Astrology> createState() => _AstrologyState();
}

class _AstrologyState extends State<Astrology> with JourneySave<Astrology> {
  Preferences get p => widget.preferences;
  int phase = 0, first = 0, second = 6;
  bool expanded = false, conversation = false;
  String reflection = '', action = '';
  void go(String page, [Object? arg]) => openPage(context, '/astro/$page', arg);
  void planets() => go('planets');
  void journal(String question) => go('journal', question);
  Future<void> selectSign(bool mine) async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          children: [
            for (final (i, s) in _signs.indexed)
              ListTile(title: Text(s.$1), onTap: () => Navigator.pop(ctx, i)),
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() {
        if (mine) {
          first = selected;
        } else {
          second = selected;
        }
        conversation = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const header = 'Astrología';
    final arg = widget.argument;
    final sign = arg is int && arg >= 0 && arg < _signs.length ? arg : 0;
    final (name, verb, element, question) = _signs[sign];
    final prompt = arg is String ? arg : question;
    switch (widget.page) {
      case '/astro/profile':
        return _BirthProfile(p);
      case '/astro/chart':
        return JourneyPage(
          header,
          'Explora qué representa una carta natal.',
          'Ejemplo ilustrativo · No corresponde a tus datos.',
          content: [
            const _Illustration(
              CustomPaint(size: Size.square(180), painter: _Chart()),
            ),
            const Text(
              'EJEMPLO · SIN POSICIONES CALCULADAS',
              style: TextStyle(color: M3.muted, fontSize: 12),
            ),
            const Tile(
              'Sol · Identidad',
              detail: 'Observa cómo tomas la iniciativa.',
            ),
            const Tile(
              'Luna · Necesidades',
              detail: 'Reconoce lo que te da seguridad.',
            ),
          ],
          button: 'Explorar los planetas',
          next: planets,
        );
      case '/astro/unknown':
        return JourneyPage(
          header,
          '¿No sabes a qué hora naciste?',
          'Puedes seguir explorando signos y planetas.',
          content: const [
            _Illustration(Icon(Icons.access_time, size: 66, color: M3.accent)),
            Tile(
              'Para conocer tu ascendente',
              detail: 'Ascendente y casas requieren la hora de nacimiento.',
            ),
            Tile(
              'Lo que sí puedes explorar',
              detail: 'Signos, planetas y preguntas de reflexión.',
            ),
          ],
          button: 'Explorar sin hora exacta',
          next: () => go('signs'),
        );
      case '/astro/signs':
        return JourneyPage(
          header,
          'Doce maneras de hacerte preguntas.',
          'Explora las preguntas que propone cada signo.',
          content: [
            TileGrid([
              for (final (i, s) in _signs.indexed)
                Material(
                  color: M3.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: M3.border),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => go('sign', i),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12,
                        children: [
                          _Glyph(i),
                          Text(s.$1, style: const TextStyle(fontSize: 15)),
                        ],
                      ),
                    ),
                  ),
                ),
            ], columns: 3),
          ],
          button: 'Explorar los planetas',
          next: planets,
        );
      case '/astro/sign':
        return JourneyPage(
          header,
          '$name · $verb',
          '$element · Una lectura simbólica, no una etiqueta.',
          content: [
            _Illustration(_Glyph(sign, size: 64)),
            Tile('La pregunta de $name', detail: question),
            const Tile(
              'Llévalo a una acción',
              detail: 'Elige un primer gesto que puedas probar hoy.',
            ),
          ],
          button: 'Escribir mi respuesta',
          next: () => journal(question),
        );
      case '/astro/planets':
        return JourneyPage(
          header,
          '¿Qué representa cada planeta?',
          'Explora qué representa cada símbolo en astrología.',
          content: [
            for (final (title, detail, q) in _planets.take(expanded ? 10 : 5))
              Tile(title, detail: detail, tap: () => journal(q)),
          ],
          button: expanded ? 'Ver menos' : 'Ver todos los símbolos',
          next: () => setState(() => expanded = !expanded),
        );
      case '/astro/moon':
        return JourneyPage(
          header,
          'Explora las fases\nde la Luna.',
          'Elige una fase para explorar una pregunta.\nRecorrido simbólico, sin fase actual asignada.',
          content: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/m3/moon.webp',
                height: 180,
                fit: BoxFit.cover,
              ),
            ),
            TileGrid([
              for (final (i, f) in _phases.indexed)
                Tile(
                  f.$1,
                  detail: f.$2,
                  active: phase == i,
                  tap: () => setState(() => phase = i),
                  large: true,
                ),
            ]),
          ],
          button: 'Escribir mi reflexión',
          next: () => journal(_phases[phase].$2),
        );
      case '/astro/transits':
        const q = '¿Qué cambio de mi vida quiero revisar?';
        return JourneyPage(
          header,
          'Explora los símbolos de los tránsitos.',
          'Explora una lectura simbólica de tránsitos.',
          content: const [
            _Illustration(
              CustomPaint(size: Size(260, 100), painter: _Chart(line: true)),
            ),
            Tile(
              'Observar antes de decidir',
              detail: 'Una lectura simbólica puede abrir preguntas, no garantizar acontecimientos.',
            ),
            Tile('Una pregunta para hoy', detail: q),
          ],
          button: 'Llevarlo a mi diario',
          next: () => journal(q),
        );
      case '/astro/bonds':
        final pair = [_signs[first], _signs[second]];
        return JourneyPage(
          header,
          'Una conversación para conocerse mejor.',
          'Dos signos, dos preguntas para conversar.',
          content: [
            Tile(
              'Tu signo de referencia',
              detail: pair.first.$1,
              tap: () => selectSign(true),
            ),
            Tile(
              'El otro signo',
              detail: pair.last.$1,
              tap: () => selectSign(false),
            ),
            if (conversation)
              for (final s in pair)
                Tile(s.$1, detail: s.$4, tap: () => journal(s.$4))
            else
              const Tile(
                'Una conversación posible',
                detail: '¿Cómo queremos decidir y escucharnos?',
              ),
            const Text(
              'Sin porcentajes de compatibilidad.\nLas respuestas las construyen las personas.',
            ),
          ],
          button: conversation
              ? 'Escribir mi reflexión'
              : 'Explorar nuestras preguntas',
          next: () => conversation
              ? journal(pair.map((s) => s.$4).join('\n'))
              : setState(() => conversation = true),
        );
      case '/astro/journal':
        return JourneyPage(
          header,
          'De la lectura a tu propia reflexión.',
          'Escribe qué reconociste de ti y qué quieres hacer.',
          content: [
            Tile('La pregunta que elegí', detail: prompt),
            NoteField(
              'Mi reflexión',
              reflection,
              (v) => setState(() => reflection = v),
              lines: 4,
            ),
            NoteField('Un paso que depende de mí', action, (v) => action = v),
            Tile(
              'Empezar una tarea',
              detail: '5 min · Guía paso a paso',
              tap: () => openPage(context, '/actions/guide', 2),
            ),
            for (final note in notes(p, 'astro_entries'))
              Tile(
                note['question'].toString(),
                detail: [
                  note['reflection'],
                  note['action'],
                ].whereType<String>().join('\n'),
              ),
          ],
          button: 'Guardar mi reflexión',
          next: saving || reflection.trim().isEmpty
              ? null
              : () => save(p, 'astro_entries', {
                  'question': prompt,
                  'reflection': reflection.trim(),
                  'action': action.trim(),
                }, then: () => Navigator.pop(context)),
          secondary: const Text(
            'Solo se guarda en este dispositivo.',
            textAlign: TextAlign.center,
          ),
        );
      case '/astro/learn':
        return JourneyPage(
          header,
          'Empieza a entender tu carta natal.',
          'Aprende qué representan sus signos, planetas y casas.',
          content: [
            for (final (i, s) in _learn.indexed)
              Material(
                color: M3.surface,
                borderRadius: BorderRadius.circular(16),
                child: ExpansionTile(
                  key: ValueKey((expanded, i)),
                  initiallyExpanded: expanded || arg == i,
                  title: Text(s.$1),
                  subtitle: Text(s.$2),
                  childrenPadding: const EdgeInsets.all(16),
                  children: [Text(s.$3)],
                ),
              ),
          ],
          button: expanded ? 'Cerrar la guía' : 'Abrir la guía',
          next: () => setState(() => expanded = !expanded),
        );
      default:
        return JourneyPage(
          header,
          'Explora los símbolos\nde la astrología.',
          'Astrología para reflexionar sobre tu vida.',
          art: 'astro',
          tabs: p,
          content: [
            JourneyButton(
              'Explora tu carta natal',
              () => go('profile'),
              emphasis: true,
            ),
            TileGrid([
              for (final (title, detail, page) in const [
                ('Mi carta natal', 'Fecha, lugar y hora', 'profile'),
                ('Signos y planetas', 'Explora los símbolos', 'signs'),
                ('Luna y ciclos', 'Preguntas sobre la Luna', 'moon'),
                ('Vínculos y diario', 'Preguntas para conversar', 'bonds'),
              ])
                Tile(title, detail: detail, tap: () => go(page), large: true),
            ]),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                for (final (label, page) in const [
                  ('Planetas', 'planets'),
                  ('Tránsitos', 'transits'),
                  ('Mi diario', 'journal'),
                  ('Guía', 'learn'),
                ])
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      backgroundColor: M3.surface,
                      side: const BorderSide(color: M3.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    onPressed: () => go(page),
                    child: Text(label),
                  ),
              ],
            ),
          ],
        );
    }
  }
}

class _BirthProfile extends StatefulWidget {
  const _BirthProfile(this.p);
  final Preferences p;
  @override
  State<_BirthProfile> createState() => _BirthProfileState();
}

class _BirthProfileState extends State<_BirthProfile> {
  late final stored = widget.p.journey['astro_profile'];
  late final data = stored is Map ? stored as Map : const {};
  late String place = data['place']?.toString() ?? '';
  late DateTime? date = DateTime.tryParse(data['date'].toString());
  late bool unknown = data['unknown'] == true;
  late String time = data['time']?.toString() ?? '08:30';
  bool remember = false, busy = false;
  String? error;
  Future<void> submit() async {
    if (remember) {
      if (date == null || place.trim().isEmpty) {
        setState(
          () => error = 'Completa la fecha y el lugar para guardar tu perfil.',
        );
        return;
      }
      setState(() => busy = true);
      try {
        await widget.p.saveJourney({
          'astro_profile': {
            'date': date!.toIso8601String(),
            'place': place.trim(),
            'unknown': unknown,
            if (!unknown) 'time': time,
          },
        });
      } catch (_) {
        if (mounted) {
          setState(() {
            busy = false;
            error = 'No se pudo guardar el perfil. Vuelve a intentarlo.';
          });
        }
        return;
      }
      if (!mounted) return;
      setState(() => busy = false);
    }
    openPage(context, unknown ? '/astro/unknown' : '/astro/chart');
  }

  @override
  Widget build(BuildContext context) => JourneyPage(
    'Astrología',
    'Datos para explorar una carta natal.',
    'Fecha, lugar y hora para preparar tu perfil natal.',
    content: [
      Tile(
        'Fecha de nacimiento',
        detail: date == null
            ? 'Elegir fecha'
            : MaterialLocalizations.of(context).formatMediumDate(date!),
        tap: () async {
          final d = await showDatePicker(
            context: context,
            initialDate: date ?? DateTime(1992, 4, 15),
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
          );
          if (mounted && d != null) setState(() => date = d);
        },
      ),
      NoteField(
        'Lugar de nacimiento',
        place,
        (v) => place = v,
        hint: 'Ciudad y país',
        lines: 1,
      ),
      if (!unknown)
        Tile(
          'Hora local de nacimiento',
          detail: time,
          tap: () async {
            final t = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(
                hour: int.parse(time.split(':').first),
                minute: int.parse(time.split(':').last),
              ),
            );
            if (mounted && t != null) {
              setState(
                () =>
                    time = MaterialLocalizations.of(context)
                        .formatTimeOfDay(t, alwaysUse24HourFormat: true),
              );
            }
          },
        ),
      Tile(
        'No sé mi hora de nacimiento',
        detail: 'Continuar sin ascendente ni casas.',
        active: unknown,
        tap: () => setState(() => unknown = !unknown),
      ),
      CheckboxListTile(
        value: remember,
        onChanged: (v) => setState(() => remember = v == true),
        title: const Text('Guardar estos datos en este dispositivo'),
      ),
      const Text('Por ahora mostramos una carta de ejemplo.'),
      if (error != null) Text(error!, style: const TextStyle(color: M3.rose)),
    ],
    button: unknown ? 'Continuar sin hora' : 'Explorar carta de ejemplo',
    next: busy ? null : submit,
  );
}

class _Glyph extends StatelessWidget {
  const _Glyph(this.index, {this.size = 34});
  final int index;
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CircleAvatar(
      radius: size / 2,
      backgroundColor: M3.accent,
      child: Text(
        '${String.fromCharCode(0x2648 + index)}\uFE0E',
        textScaler: TextScaler.noScaling,
        style: TextStyle(color: M3.bg, fontSize: size * .7),
      ),
    ),
  );
}

class _Illustration extends StatelessWidget {
  const _Illustration(this.child);
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    height: 200,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: M3.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: M3.border),
    ),
    child: child,
  );
}

class _Chart extends CustomPainter {
  const _Chart({this.line = false});
  final bool line;
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = M3.mint
      ..style = PaintingStyle.stroke;
    if (line) {
      Offset? prev;
      for (final (i, h) in [0.9, 0.6, 0.8, 0.3, 0.5, 0.1].indexed) {
        final point = Offset(i * s.width / 5, h * s.height);
        if (prev != null) c.drawLine(prev, point, p);
        c.drawCircle(point, 3, p);
        prev = point;
      }
    } else {
      final center = s.center(Offset.zero);
      for (final r in [6.0, 34.0, 66.0, 88.0]) {
        c.drawCircle(center, r, p);
      }
      for (var i = 0; i < 12; i++) {
        c.drawLine(
          center + Offset.fromDirection(i * math.pi / 6, 66),
          center + Offset.fromDirection(i * math.pi / 6, 88),
          p,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Chart oldDelegate) => oldDelegate.line != line;
}
