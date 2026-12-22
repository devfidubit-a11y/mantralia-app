import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/guides.dart';
import '../core/preferences.dart';
import '../core/wishes.dart';
import 'immersive.dart' show GuidedSession;
import 'ritual_page.dart';

const _phrases = {
  'Confianza': [
    'Puedo dar un paso pequeño',
    'Estoy aprendiendo a confiar en mí',
    'Puedo mostrar mi trabajo',
  ],
  'Amor propio': [
    'Puedo tratarme con cariño',
    'Merezco tiempo para descansar',
    'Puedo hablarme con respeto',
  ],
  'Abundancia': [
    'Aprecio lo que ya tengo',
    'Puedo aceptar ayuda',
    'Reconozco lo que me sostiene',
  ],
  'Límites': [
    'Puedo decir que no',
    'Puedo pedir tiempo para pensar',
    'Mi descanso también importa',
  ],
};

class Affirmations extends StatefulWidget {
  const Affirmations(this.p, {super.key, this.personal = false});
  final Preferences p;
  final bool personal;
  @override
  State<Affirmations> createState() => _AffirmationsState();
}

class _AffirmationsState extends State<Affirmations>
    with JourneySave<Affirmations> {
  late int stage = widget.personal ? 1 : 0;
  int topic = 0, mode = 2, count = 0;
  late int selected = widget.personal ? 3 : 0;
  String custom = '', action = '';
  bool missing = false;
  String get theme => _phrases.keys.elementAt(topic);
  List<String> get phrases => _phrases[theme]!;
  String get phrase => selected == 3 ? custom.trim() : phrases[selected];
  List<String> get favorites =>
      (widget.p.journey['favorite_phrases'] as List?)
          ?.whereType<String>()
          .toList() ??
      [];
  void go(int n) => setState(() {
    stage = n;
    missing = false;
  });
  Future<void> favorite() async {
    final list = favorites;
    if (!list.remove(phrase)) list.add(phrase);
    setState(() => saving = true);
    try {
      await widget.p.saveJourney({'favorite_phrases': list});
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo guardar. Vuelve a intentarlo.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    void exit() => Navigator.pop(context);
    void back() => go(stage - 1);
    void edit() {
      count = 0;
      go(1);
    }

    const modes = ['Guía escrita', 'Mi voz', 'En silencio'];
    return StepView(
      first: stage == 0,
      back: back,
      child: switch (stage) {
        0 => JourneyPage(
          'Afirmaciones',
          'Elige un tema.',
          '¿Qué necesitas hoy?',
          thumbnail: 'affirm',
          content: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: M3.accentSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  '4 temas',
                  style: TextStyle(
                    color: M3.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Choices(
              _phrases.keys.toList(),
              topic,
              (v) => setState(() {
                topic = v;
                selected = 0;
              }),
              hint: const [
                'Dar un paso sin esperar a sentirme perfecto',
                'Tratarme con respeto',
                'Apreciar lo que tengo',
                'Cuidar mi tiempo',
              ][topic],
            ),
            for (final f in favorites)
              Tile(
                f,
                detail: 'Favorita',
                tap: () {
                  selected = 3;
                  custom = f;
                  go(2);
                },
              ),
          ],
          button: 'Encontrar mi frase',
          next: () => go(1),
        ),
        1 => JourneyPage(
          missing ? 'Tus palabras · revisar' : '$theme · tus palabras',
          missing
              ? 'Falta escribir tu frase.'
              : 'Encuentra una frase que puedas creer.',
          missing
              ? 'Puedes escribirla o partir de una sugerencia.'
              : 'Elige la frase que te resulte más cercana hoy.',
          back: back,
          content: [
            Choices(
              [...phrases, 'Mi versión personal'],
              selected,
              (v) => setState(() {
                selected = v;
                missing = false;
              }),
              hint: topic == 0 && selected == 0
                  ? 'Para cuando te cuesta empezar'
                  : '',
            ),
            if (selected == 3)
              NoteField(
                'Mi frase',
                custom,
                (v) => custom = v,
                error: missing
                    ? 'Escribe una frase o elige una sugerencia.'
                    : null,
              ),
          ],
          button: 'Usar esta afirmación',
          next: () {
            if (phrase.isEmpty) {
              setState(() => missing = true);
            } else {
              count = 0;
              go(2);
            }
          },
          secondary: missing
              ? TextButton(
                  onPressed: () => setState(() {
                    selected = 0;
                    missing = false;
                  }),
                  child: const Text('Volver a las frases'),
                )
              : null,
        ),
        2 => JourneyPage(
          'Afirmación · tu ritmo',
          'Repite una frase con tus propias palabras.',
          'Repite tu afirmación con una guía o en silencio.',
          art: 'repeat',
          height: 224,
          back: back,
          content: [
            Tile('MI AFIRMACIÓN', detail: phrase),
            Choices(modes, mode, (v) => setState(() => mode = v)),
          ],
          button: 'Comenzar · 5 rondas',
          next: () => go(3),
          secondary: TextButton(
            onPressed: edit,
            child: const Text('Editar mi afirmación'),
          ),
        ),
        3 => JourneyPage(
          'AFIRMACIÓN · REPETICIÓN',
          phrase,
          const [
            'Lee la frase, haz una pausa y vuelve a repetirla.',
            'REPITE EN VOZ BAJA',
            'REPITE EN SILENCIO',
          ][mode],
          center: true,
          back: () => go(4),
          content: [
            const SizedBox(height: 30),
            Text(
              '$count de 5 repeticiones',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 23),
            ),
            Row(
              spacing: 6,
              children: [
                for (int n = 1; n <= 5; n++)
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: n <= count ? M3.accentSoft : M3.surface,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Text('$n'),
                    ),
                  ),
              ],
            ),
            Wrap(
              alignment: WrapAlignment.spaceAround,
              children: [
                TextButton(
                  onPressed: count > 0 ? () => setState(() => count--) : null,
                  child: const Text('Deshacer'),
                ),
                TextButton(onPressed: edit, child: const Text('Editar frase')),
              ],
            ),
          ],
          button: count == 5 ? 'Continuar' : 'Ya la repetí',
          next: () => count == 5 ? go(4) : setState(() => count++),
          secondary: TextButton(
            onPressed: () => go(4),
            child: const Text('Terminar ahora'),
          ),
        ),
        _ => JourneyPage(
          'Después de tu afirmación',
          'Elige una acción relacionada con tu frase.',
          'Una palabra, una nota o simplemente continuar. El registro es opcional.',
          back: back,
          content: [
            TextButton(
              onPressed: saving ? null : favorite,
              child: Text(
                favorites.contains(phrase)
                    ? 'Quitar de mis favoritas'
                    : 'Guardar en mis favoritas',
              ),
            ),
            Tile('HOY ME RECORDÉ', detail: phrase, number: 1),
            NoteField(
              '¿Qué acción relacionas con esta frase?',
              action,
              (v) => action = v,
            ),
            Tile(
              'Responderte con respeto',
              detail: '3 min · Guía paso a paso',
              tap: () => openPage(context, '/actions/guide', 1),
            ),
          ],
          button: 'Guardar en mi diario',
          next: saving
              ? null
              : () => save(widget.p, 'affirmation_entries', {
                  'phrase': phrase,
                  'count': count,
                  'action': action.trim(),
                }, then: exit),
          secondary: TextButton(
            onPressed: exit,
            child: const Text('Terminar sin registrar'),
          ),
        ),
      },
    );
  }
}

class WishFlow extends StatefulWidget {
  const WishFlow(this.p, {super.key, this.initial});
  final Preferences p;
  final String? initial;
  @override
  State<WishFlow> createState() => _WishFlowState();
}

class _WishFlowState extends State<WishFlow> {
  static const themes = [
    'Prosperidad y dinero',
    'Confianza para avanzar',
    'Amor y vínculos',
    'Un nuevo comienzo',
    'O escribe tu propia intención',
  ];
  late int stage = widget.initial == null ? 0 : 2;
  int choice = 0;
  String personal = '', wish = '', step = '';
  late String topic = widget.initial ?? '';
  bool missing = false;
  DateTime? reminder;
  bool saving = false;
  bool blocked = false;
  String? error;
  void go(int n) => setState(() {
    stage = n;
    missing = false;
  });
  int origin = 0;
  void showTaskGuide() {
    final guide = actionsGuides[2];
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(guide.title),
        content: Column(
          spacing: 12,
          children: [
            for (final (i, action) in guide.steps.indexed)
              Tile(action, number: i + 1),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Volver a mi paso'),
          ),
        ],
      ),
    );
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        reminder ?? DateTime.now().add(const Duration(hours: 1)),
      ),
      helpText: 'Hora del recordatorio',
      confirmText: 'Elegir hora',
    );
    if (mounted && picked != null) {
      setState(() {
        reminder = nextCommitment(DateTime.now(), picked.hour, picked.minute);
        error = null;
      });
    }
  }

  Future<void> commit(bool include) async {
    if (saving) return;
    if (step.trim().isEmpty) {
      setState(() => missing = true);
      return;
    }
    final when = include ? reminder : null;
    final service = widget.p.reminders;
    setState(() {
      error = null;
      saving = true;
    });
    try {
      if (when != null) {
        if (service != null && !await service.permitted(request: !blocked)) {
          if (mounted) setState(() => blocked = true);
          return;
        }
        if (!mounted) return;
        if (!when.isAfter(DateTime.now())) {
          setState(
            () => error =
                'La hora ya pasó. Elige otra hora o guarda sin recordatorio.',
          );
          return;
        }
      }
      await widget.p.addWish(topic: topic, wish: wish, step: step, when: when);
      if (mounted) finishAt(context, '/home');
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'No se pudo guardar. Inténtalo de nuevo o guarda sin recordatorio.',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> settings() async {
    try {
      if (await widget.p.reminders!.openSettings()) return;
    } catch (_) {
      // Fall back to manual settings.
    }
    if (mounted) {
      setState(
        () => error =
            'Busca Mantralia en los ajustes de notificaciones del teléfono.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    void back() {
      if (!saving) go(stage == 2 ? origin : stage - 1);
    }

    const header = 'Peticiones al universo';
    return StepView(
      first: stage == 0,
      back: back,
      child: switch (stage) {
        0 => JourneyPage(
          'Peticiones',
          header,
          'Elige un tema y escribe tu petición.',
          tabs: widget.p,
          content: [
            for (final (i, item) in const [
              ('Prosperidad', 'Un proyecto u oportunidad que deseas cultivar.'),
              ('Abundancia', 'Algo que aprecias y te gustaría cuidar.'),
              (
                'Una petición personal',
                'Un vínculo, un cambio o un deseo que es tuyo.',
              ),
            ].indexed)
              Tile(
                item.$1,
                detail: item.$2,
                thumb: 'wish$i',
                large: true,
                tap: () {
                  origin = 0;
                  topic = item.$1;
                  go(2);
                },
              ),
            OutlinedButton(
              onPressed: () => go(1),
              child: const Text('Ver más intenciones'),
            ),
          ],
        ),
        1 => JourneyPage(
          header,
          '¿Qué intención te acompaña?',
          'Elige una opción o escribe la tuya.',
          back: back,
          content: [
            Choices(themes, choice, (v) => setState(() => choice = v)),
            if (choice == 4)
              NoteField(
                'Mi intención',
                personal,
                (v) => setState(() => personal = v),
              ),
          ],
          button: 'Escribir mi petición',
          next: choice == 4 && personal.trim().isEmpty
              ? null
              : () {
                  origin = 1;
                  topic = choice == 4 ? personal.trim() : themes[choice];
                  go(2);
                },
        ),
        2 => JourneyPage(
          missing ? 'Tu petición · revisar' : 'Peticiones · escritura',
          missing ? '¿Qué quieres pedir?' : 'Escribe tu petición al universo.',
          'Escribe tu deseo en primera persona.',
          back: back,
          art: missing ? null : 'write',
          content: [
            Text(topic, style: const TextStyle(color: M3.accent)),
            NoteField(
              'Lo que deseo',
              wish,
              (v) => wish = v,
              hint: 'Escribe lo que quieres hacer o cambiar…',
              lines: 4,
              error: missing ? 'Escribe qué te gustaría que cambiara.' : null,
            ),
            const Text('Puedes empezar así: «Me gustaría…»'),
            const Text('Puedes releer tu frase antes de empezar el ritual.'),
          ],
          button: missing ? 'Preparar mi ritual' : 'Revisar mi petición',
          next: () =>
              wish.trim().isEmpty ? setState(() => missing = true) : go(3),
          secondary: missing
              ? TextButton(
                  onPressed: back,
                  child: const Text('Volver a elegir intención'),
                )
              : null,
        ),
        3 => JourneyPage(
          'Peticiones · preparación',
          'Tu petición, en tres pasos.',
          'Lee tu frase y sigue el ritual a tu ritmo.',
          art: 'prepare',
          height: 210,
          back: back,
          content: [
            Tile('MI PETICIÓN', detail: wish.trim()),
            const Tile('Reconocer', number: 1),
            const Tile('Imaginar', number: 2),
            const Tile('Actuar', number: 3),
          ],
          button: 'Empezar el ritual',
          next: () => go(4),
          secondary: TextButton(
            onPressed: back,
            child: const Text('Editar mi petición'),
          ),
        ),
        4 => JourneyPage(
          'Peticiones · ritual',
          'Imagina tu próximo paso',
          '',
          art: 'ritual',
          height: 345,
          back: back,
          content: [
            for (final (i, item) in const [
              ('01  Reconoce', 'Lee tu petición. ¿Qué tienes ya a tu favor?'),
              ('02  Imagina', 'Imagínate en ese lugar. ¿Qué estás haciendo?'),
              ('03  Elige', 'Elige algo que dependa de ti y puedas hacer hoy.'),
            ].indexed) ...[
              if (i > 0) const Divider(height: 1, color: M3.border),
              Text(
                item.$1,
                style: const TextStyle(
                  color: M3.accent,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                item.$2,
                style: const TextStyle(color: M3.body, fontSize: 16),
              ),
            ],
          ],
          button: 'Elegir mi próximo paso',
          next: () => go(5),
          secondary: TextButton(
            onPressed: () => finishAt(context, '/home'),
            child: const Text('Terminar aquí y volver a Inicio'),
          ),
        ),
        _ => JourneyPage(
          'Del ritual a tu día',
          '¿Qué paso quieres dar ahora?',
          'Elige una acción. El recordatorio es opcional.',
          back: back,
          content: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: Icon(Icons.schedule, size: 16, color: M3.accent),
                label: Text('Tu compromiso'),
                labelStyle: TextStyle(color: M3.accent),
                side: BorderSide.none,
                shape: StadiumBorder(),
                backgroundColor: M3.accentSoft,
              ),
            ),
            Tile(
              'MI PETICIÓN',
              leading: const CircleAvatar(
                radius: 18,
                backgroundColor: M3.accentSoft,
                foregroundColor: M3.ink,
                child: Text('1'),
              ),
              detail: '“${wish.trim()}”',
            ),
            TextFormField(
              initialValue: step,
              enabled: !saving,
              onChanged: (v) {
                step = v;
                if (missing && v.trim().isNotEmpty) {
                  setState(() => missing = false);
                }
              },
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(
                constraints: const BoxConstraints(minHeight: 72),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
                prefixIcon: const Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    '2',
                    style: TextStyle(
                      color: M3.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 60),
                labelText: 'Mi siguiente paso',
                labelStyle: const TextStyle(
                  color: M3.ink,
                  fontWeight: FontWeight.w600,
                ),
                filled: true,
                fillColor: M3.surface,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: M3.border),
                ),
                errorText: missing ? 'Escribe el paso que quieres dar.' : null,
                errorMaxLines: 3,
              ),
            ),
            Tile(
              reminder == null
                  ? 'Añadir un recordatorio'
                  : 'Cambiar el recordatorio',
              leading: const SizedBox(
                width: 36,
                child: Text(
                  '3',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: M3.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              detail: reminder == null
                  ? ''
                  : '${wishTime(context, reminder!)} · ${widget.p.reminders == null ? "Solo con la app abierta" : "Una vez"}',
              tap: saving ? null : pickTime,
            ),
            if (blocked) ...[
              const Text(
                'Los avisos están bloqueados. Actívalos en Ajustes y vuelve a guardar, o continúa sin recordatorio.',
              ),
              OutlinedButton(
                onPressed: saving ? null : settings,
                child: const Text('Abrir Ajustes del teléfono'),
              ),
            ],
            if (error != null)
              Semantics(
                liveRegion: true,
                child: Text(error!, style: const TextStyle(color: M3.rose)),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Material(
                color: M3.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: M3.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  dense: true,
                  title: Text(
                    actionsGuides[2].title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    '5 min · Guía paso a paso',
                    style: TextStyle(color: M3.body, fontSize: 12),
                  ),
                  trailing: const Icon(
                    Icons.arrow_circle_right,
                    color: M3.accent,
                    size: 20,
                  ),
                  onTap: saving ? null : showTaskGuide,
                ),
              ),
            ),
          ],
          button: 'Guardar petición y paso',
          next: saving ? null : () => commit(true),
          secondary: TextButton(
            onPressed: saving ? null : () => commit(false),
            child: const Text('Guardar sin recordatorio'),
          ),
        ),
      },
    );
  }
}

class IntentionPage extends StatelessWidget {
  const IntentionPage(this.p, this.page, {super.key});
  final Preferences p;
  final String page;
  @override
  Widget build(BuildContext context) {
    final manifest = page == '/manifest', prosper = page == '/prosper';
    final title = manifest
        ? 'Visualizar una intención'
        : prosper
        ? 'Prosperidad'
        : 'Abundancia';
    void visualize() => openPage(
      context,
      '/immersive/prepare',
      GuidedSession(
        manifest ? 'Visualizar una intención' : 'Visualizar una oportunidad',
        'Ensayo mental',
        5,
        'practice_1',
        instructions: const [
          'Elige una situación concreta que te importe.',
          'Imagina lo que puedes hacer en esa situación, paso a paso.',
          'Al terminar, quédate con una acción que puedas probar hoy.',
        ],
      ),
    );
    void gratitude(int n) => openPage(context, '/gratitude/write', n);
    return JourneyPage(
      manifest ? 'Prácticas' : title,
      title,
      manifest
          ? '¿Qué te gustaría que pasara?'
          : prosper
          ? 'Dale forma a un proyecto que te importa.'
          : '¿Qué te sostuvo hoy?',
      tabs: p,
      content: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(
            'assets/m3$page.webp',
            height: 172,
            fit: BoxFit.cover,
          ),
        ),
        if (manifest) ...[
          const Tile('Ensaya tu paso', detail: 'Imagina una escena de hoy.'),
          JourneyButton('Preparar mi visualización', visualize),
          const SectionTitle('Otras formas de empezar'),
          for (final (name, detail, route) in const [
            ('Peticiones al universo', 'Escribe un deseo.', '/wishes'),
            ('Mantras', 'Crea una frase breve.', '/mantra'),
            ('Afirmaciones', 'Elige una frase para ti.', '/affirmations'),
            (
              'Mapa de intención',
              'Explora tu deseo por etapas.',
              '/wishes/map',
            ),
          ])
            Tile(name, detail: detail, tap: () => openPage(context, route)),
        ] else if (prosper) ...[
          const Tile(
            'Tu próximo paso',
            detail: 'Elige una tarea pequeña que acerque tu proyecto a lo que deseas.',
          ),
          JourneyButton(
            'Elegir un paso · 5 min',
            () => openPage(context, '/actions/step', 2),
          ),
          const SectionTitle('Prepara el terreno'),
          Tile(
            'Reconocer una capacidad',
            detail: 'Recuerda algo que ya sabes hacer.',
            tap: () => openPage(context, '/actions/guide', 0),
          ),
          Tile(
            'Nombrar tu deseo',
            detail: 'Pon en palabras lo que quieres cultivar.',
            tap: () => openPage(context, '/wishes/map', 'Prosperidad'),
          ),
          Tile(
            'Visualizar una oportunidad',
            detail: 'Ensaya una situación que te importe.',
            tap: visualize,
          ),
        ] else ...[
          const Tile(
            'Tres cosas que valoras',
            detail: 'Piensa en un gesto, una persona y un momento.',
          ),
          JourneyButton('Escribir · 3 min', () => gratitude(0)),
          const SectionTitle('También puedes probar'),
          Tile(
            'Lo que sí hubo',
            detail: 'Elige un momento de hoy.',
            tap: () => gratitude(2),
          ),
          Tile(
            'Reconocer una ayuda',
            detail: '¿Quién te hizo el día más fácil?',
            tap: () => gratitude(1),
          ),
          Tile(
            'Ritual de abundancia',
            detail: 'Aprecia algo que ya tienes · 3 min',
            tap: () => openPage(context, '/wishes/map', 'Abundancia'),
          ),
        ],
      ],
    );
  }
}

class GratitudeNote extends StatefulWidget {
  const GratitudeNote(this.p, this.index, {super.key});
  final Preferences p;
  final int index;
  @override
  State<GratitudeNote> createState() => _GratitudeNoteState();
}

class _GratitudeNoteState extends State<GratitudeNote>
    with JourneySave<GratitudeNote> {
  final values = {'Un gesto': '', 'Una persona': '', 'Un momento': ''};
  @override
  Widget build(BuildContext context) => JourneyPage(
    'Abundancia',
    'Tres cosas que valoras',
    'Piensa en un gesto, una persona y un momento.',
    content: [
      for (int i = 0; i < 3; i++)
        field(values.keys.elementAt((widget.index + i) % 3)),
    ],
    button: 'Guardar en mi diario',
    next: saving || values.values.every((v) => v.isEmpty)
        ? null
        : () => save(
            widget.p,
            'gratitude_entries',
            values,
            then: () => Navigator.pop(context),
          ),
  );
  Widget field(String name) => NoteField(
    name,
    values[name]!,
    (v) => setState(() => values[name] = v.trim()),
  );
}

String wishTime(BuildContext context, DateTime when) {
  final date = MaterialLocalizations.of(context).formatCompactDate(when);
  return '$date · ${TimeOfDay.fromDateTime(when).format(context)}';
}

class WishCommitment extends StatefulWidget {
  const WishCommitment(this.p, this.id, {super.key});
  final Preferences p;
  final int? id;
  @override
  State<WishCommitment> createState() => _WishCommitmentState();
}

class _WishCommitmentState extends State<WishCommitment> {
  bool busy = false;

  Future<void> cancel(int id) async {
    setState(() => busy = true);
    try {
      await widget.p.cancelWishReminder(id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo quitar el aviso. Vuelve a intentarlo.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    final row = id == null ? null : widget.p.wishById(id);
    if (id == null || row == null) {
      return JourneyPage(
        'Peticiones',
        'Tu compromiso',
        'Esta petición ya no está disponible.',
        button: 'Mis reflexiones',
        next: () => Navigator.pushReplacementNamed(context, '/reflections'),
      );
    }
    final when = reminderDate(row);
    final task = row['step'] as String;
    return JourneyPage(
      'Del ritual a tu día',
      'Tu compromiso',
      row['topic'] as String,
      content: [
        Tile('MI PETICIÓN', number: 1, detail: row['wish'] as String),
        Tile('Mi siguiente paso', number: 2, detail: task),
        if (when != null) ...[
          Tile('Recordatorio', number: 3, detail: wishTime(context, when)),
          if (when.isAfter(DateTime.now()))
            TextButton(
              onPressed: busy ? null : () => cancel(id),
              child: const Text('Quitar recordatorio'),
            ),
        ],
      ],
      button: 'Empezar mi paso',
      next: busy ? null : () => openPage(context, '/actions/step', task),
    );
  }
}
