import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/preferences.dart';
import 'paywall.dart' show PaywallBenefits;

class _StorySlide {
  const _StorySlide(this.eyebrow, this.title, this.body, this.pillars, this.image);
  final String eyebrow;
  final String title;
  final String body;
  final List<(String, String)> pillars;
  final String image;
}

const _slides = <_StorySlide>[
  _StorySlide(
    '01 · RECONOCE',
    'Haz una pausa antes de seguir.',
    'Cuando algo llame tu atención, tómate un momento para respirar.',
    [('send', 'RECONOCE'), ('play_arrow', 'ELIGE'), ('edit_note', 'ACTÚA')],
    'onb_story',
  ),
  _StorySlide(
    '02 · ESCUCHA',
    '¿Qué necesitas ahora?',
    'Ponle nombre a lo que sientes. Eso te ayudará a elegir una práctica.',
    [('chat_bubble', 'NOMBRA'), ('visibility', 'VISUALIZA'), ('arrow_outward', 'ACTÚA')],
    'onb_clarity',
  ),
  _StorySlide(
    '03 · ELIGE',
    'Elige un paso para hoy.',
    'Escribe una acción pequeña que puedas hacer hoy.',
    [('tag', 'NOMBRA'), ('arrow_outward', 'ELIGE'), ('track_changes', 'AVANZA')],
    'onb_purpose',
  ),
  _StorySlide(
    '04 · PRACTICA',
    'Haz un poco cada día.',
    'Prueba una meditación breve o repite una frase que te ayude.',
    [('play_arrow', 'PRACTICA'), ('repeat', 'REPITE'), ('calendar_month', 'SOSTIENE')],
    'onb_practice',
  ),
  _StorySlide(
    '05 · IMAGINA',
    '¿Cómo quieres acabar el día?',
    'Imagina cómo quieres sentirte y elige una acción que te acerque a eso.',
    [('chat_bubble', 'IMAGINA'), ('visibility', 'ELIGE'), ('arrow_outward', 'AVANZA')],
    'onb_intention',
  ),
  _StorySlide(
    '06 · PERSONALIZA',
    'Elige tu ritmo.',
    'Dinos qué quieres trabajar y cuánto tiempo tienes.',
    [('verified_user', 'PRIVADO'), ('person', 'PERSONAL'), ('tune', 'A TU RITMO')],
    'onb_pause',
  ),
];

const _clues = [
  ('«Necesito descansar antes de seguir».', 'Poner una pausa de tres minutos sin pantallas.'),
  ('«Quiero empezar sin forzar».', 'Escribir una frase que puedas sostener hoy.'),
];
const _purposeClues = [
  ('«Caminaré diez minutos después de comer».', 'Elige un paso que dependa solo de ti.'),
  ('«Responderé ese mensaje con calma».', 'Nombra la acción y el momento del día.'),
];
const _practiceClues = [
  ('Vincula tu práctica a un hábito, como tomar café.', 'Repítelo una vez al día durante una semana.'),
  ('Prueba una afirmación mientras respiras.', 'Dos minutos bastan para recordar tu intención.'),
];

class OnboardingStoryScreen extends StatefulWidget {
  const OnboardingStoryScreen({super.key, required this.preferences, this.index = 0});
  final Preferences preferences;
  final int index;
  @override
  State<OnboardingStoryScreen> createState() => _OnboardingStoryScreenState();
}

class _OnboardingStoryScreenState extends State<OnboardingStoryScreen> {
  late int index = widget.index.clamp(0, _slides.length - 1);

  Future<void> skip() async {
    if (mounted) Navigator.pushReplacementNamed(context, '/onboarding/priorities');
  }

  void next() {
    if (index < _slides.length - 1) {
      setState(() => index += 1);
    } else {
      Navigator.pushNamed(context, '/onboarding/priorities');
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[index];
    final last = index == _slides.length - 1;
    final extra = switch (index) {
      1 => _clues,
      2 => _purposeClues,
      3 => _practiceClues,
      _ => const <(String, String)>[],
    };
    return Scaffold(
      backgroundColor: M3.bg,
      body: AppFrame(
        image: 'assets/m3/${slide.image}.jpg',
        alignment: Alignment.topCenter,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xBF0B141B), Color(0xBF0B141B), Color(0xFF101819)],
          stops: [0, 0.35, 0.62],
        ),
        child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Row(
                        children: [
                          const BrandPill(
                            height: 34,
                            width: 136,
                            fill: Color(0xEB152122),
                            border: M3.border,
                            textColor: Colors.white,
                            fontSize: 13.5,
                            textSpacing: -0.44,
                          ),
                          const Spacer(),
                          Semantics(
                            button: true,
                            label: 'Saltar introducción',
                            child: InkWell(
                              borderRadius: BorderRadius.circular(17),
                              onTap: skip,
                              child: Container(
                                constraints: const BoxConstraints(minWidth: 66, minHeight: 34),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: M3.pill,
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(color: M3.border),
                                ),
                                child: const Text('SALTAR', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Expanded(
                      flex: 5,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(slide.eyebrow, style: const TextStyle(color: M3.accent, fontSize: 12, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 10),
                              Text(
                                slide.title,
                                style: const TextStyle(
                                  color: M3.ink,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.6,
                                  height: 1.13,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                slide.body,
                                style: const TextStyle(color: M3.body, fontSize: 16, fontWeight: FontWeight.w500, height: 1.38),
                              ),
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  for (final (icon, label) in slide.pillars)
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.only(right: 8),
                                        child: Container(
                                          constraints: const BoxConstraints(minHeight: 58),
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
                                          decoration: BoxDecoration(
                                            color: M3.surface,
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(color: M3.border),
                                          ),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Glyph(icon, size: 16, color: M3.accent),
                                              const SizedBox(height: 4),
                                              Text(label, textAlign: TextAlign.center, style: const TextStyle(color: M3.body, fontSize: 12, fontWeight: FontWeight.w800)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if (extra.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                for (final (label, text) in extra)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: M3.surfaceElevated,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(top: 1),
                                          child: Glyph('arrow_outward', size: 16, color: M3.accent),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(label, style: const TextStyle(color: M3.accent, fontSize: 12, fontWeight: FontWeight.w800)),
                                              const SizedBox(height: 3),
                                              Text(text, style: const TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w600, height: 1.35)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PrimaryAction(
                            label: last ? 'Elegir mis prioridades' : 'Continuar',
                            onPressed: next,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < _slides.length; i++)
                                Container(
                                  width: i == index ? 22 : 6,
                                  height: 6,
                                  margin: const EdgeInsets.symmetric(horizontal: 3),
                                  decoration: BoxDecoration(
                                    color: i == index ? M3.accent : M3.border,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${index + 1} de ${_slides.length}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: M3.muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ),
    );
  }
}

class OnboardingPrioritiesScreen extends StatefulWidget {
  const OnboardingPrioritiesScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<OnboardingPrioritiesScreen> createState() => _OnboardingPrioritiesScreenState();
}

class _OnboardingPrioritiesScreenState extends State<OnboardingPrioritiesScreen> {
  static const options = [
    ('Abundancia', 'check'),
    ('Salud y vitalidad', 'check'),
    ('Trabajo', 'check'),
    ('Estrés y ansiedad', 'waves'),
    ('Ánimo bajo', 'water_drop'),
    ('Duelo y pérdida', 'favorite'),
    ('Sueño e insomnio', 'dark_mode'),
    ('Limpieza energética', 'star'),
    ('Autoestima y confianza', 'verified_user'),
    ('Relaciones y amor', 'person'),
    ('Propósito y cambios', 'explore'),
    ('Enfoque y hábitos', 'track_changes'),
  ];
  late final Set<String> selected = widget.preferences.priorities.isEmpty
      ? {'Abundancia', 'Salud y vitalidad', 'Trabajo'}
      : {...widget.preferences.priorities};
  bool saving = false;
  String? error;

  Future<void> save() async {
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await widget.preferences.savePriorities(selected.toList());
      if (mounted) Navigator.pushNamed(context, '/onboarding/duration');
    } catch (_) {
      if (mounted) setState(() => error = 'No pudimos guardar tus prioridades.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chosen = options.map((o) => o.$1).where(selected.contains).toList();
    return Celestial(
      tint: const Color(0xFF3B6260),
      child: ScreenScroll(
        gap: 14,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          _OnbTop(step: 1, total: 3),
          Cover(
            image: 'onb_priorities',
            height: 146,
            radius: 22,
            padding: EdgeInsets.zero,
            align: Alignment.bottomLeft,
            child: Transform.translate(
              offset: const Offset(16, -36),
              child: const GlassPill(icon: 'tune', label: 'EXPERIENCIA PERSONAL', textColor: M3.ink),
            ),
          ),
          const Text('¿Qué te importa hoy?', style: TextStyle(color: M3.ink, fontSize: 27, fontWeight: FontWeight.w800, letterSpacing: -0.5, height: 1.15)),
          const Text('Elige hasta tres prioridades.', style: TextStyle(color: M3.body, fontSize: 15, fontWeight: FontWeight.w500)),
          Row(
            children: const [
              Text('PRIORIDADES', style: TextStyle(color: M3.ink, fontSize: 12, fontWeight: FontWeight.w800)),
              Spacer(),
              Text('HASTA 3', style: TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w800)),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 12,
            children: [
              for (final (label, icon) in options)
                _PriorityChip(
                  label: label,
                  icon: icon,
                  selected: selected.contains(label),
                  onTap: () {
                    if (selected.contains(label)) {
                      setState(() => selected.remove(label));
                    } else if (selected.length < 3) {
                      setState(() => selected.add(label));
                    } else {
                      setState(() => error = 'Puedes elegir hasta tres prioridades.');
                    }
                  },
                ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: M3.surfaceElevated, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                const Glyph('star', size: 17, color: M3.accent),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    chosen.isEmpty ? 'Elige al menos una prioridad' : chosen.join(' · '),
                    style: const TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          if (error != null) ErrorNote(error!),
          PrimaryAction(label: saving ? 'Guardando...' : 'Continuar', onPressed: selected.isEmpty || saving ? null : save),
          const Text(
            'No es un diagnóstico. Puedes cambiar tu elección cuando quieras.',
            textAlign: TextAlign.center,
            style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({required this.label, required this.icon, required this.selected, required this.onTap});
  final String label;
  final String icon;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? M3.accentSoft : M3.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: selected ? M3.accent : M3.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconBadge(
              icon: selected ? 'check' : icon,
              color: selected ? M3.onAccent : M3.accent,
              background: selected ? M3.accent : M3.accentSoft,
              size: 30,
              radius: 10,
              iconSize: 17,
            ),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    ),
  );
}

class _OnbTop extends StatelessWidget {
  const _OnbTop({required this.step, required this.total, this.badge});
  final int step;
  final int total;
  final String? badge;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Semantics(
        button: true,
        label: 'Volver',
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: M3.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: M3.border),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.maybePop(context),
            icon: const Glyph('chevron_left', size: 20),
          ),
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Row(
          children: [
            for (var i = 1; i <= total; i++)
              Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: i < total ? 6 : 0),
                  decoration: BoxDecoration(
                    color: i <= step ? M3.accent : M3.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(width: 16),
      Container(
        width: 80,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: M3.accentSoft, borderRadius: BorderRadius.circular(15)),
        child: Text(badge ?? '$step DE $total', style: const TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w800)),
      ),
    ],
  );
}

class OnboardingDurationScreen extends StatefulWidget {
  const OnboardingDurationScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<OnboardingDurationScreen> createState() => _OnboardingDurationScreenState();
}

class _OnboardingDurationScreenState extends State<OnboardingDurationScreen> {
  static const options = [
    (3, '3 minutos', 'Intención rápida', 'diamond'),
    (5, '5 minutos', 'Meditación corta', 'check'),
    (10, '10 minutos', 'Visualizar y escribir', 'image'),
    (15, '15 minutos', 'Ritual completo', 'redeem'),
  ];
  late int selected = [3, 5, 10, 15].contains(widget.preferences.minutes) ? widget.preferences.minutes : 5;
  bool saving = false;

  Future<void> save() async {
    setState(() => saving = true);
    await widget.preferences.saveJourney({'minutes': selected});
    if (!mounted) return;
    setState(() => saving = false);
    Navigator.pushNamed(context, '/onboarding/mood');
  }

  @override
  Widget build(BuildContext context) => Celestial(
    tint: const Color(0xFF684D47),
    child: ScreenScroll(
      gap: 14,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        const _OnbTop(step: 2, total: 3),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Cover(
              image: 'onb_duration',
              height: 146,
              radius: 22,
              padding: EdgeInsets.zero,
              align: Alignment.bottomLeft,
              child: const SizedBox.expand(),
            ),
            const Positioned(
              left: 16,
              bottom: 12,
              child: Text('TU PRÁCTICA · TU RITMO', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        const Text('DISEÑA UN RITUAL POSIBLE', style: TextStyle(color: M3.accent, fontSize: 12, fontWeight: FontWeight.w800)),
        const Text('¿Cuánto tiempo tienes?', style: TextStyle(color: M3.ink, fontSize: 27, fontWeight: FontWeight.w800, letterSpacing: -0.5, height: 1.15)),
        const Text('Elige una duración que puedas repetir.', style: TextStyle(color: M3.body, fontSize: 15, fontWeight: FontWeight.w500)),
        for (var i = 0; i < options.length; i += 2)
          Row(
            children: [
              Expanded(child: _durationCard(options[i])),
              const SizedBox(width: 12),
              Expanded(child: _durationCard(options[i + 1])),
            ],
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: M3.mintSoft, borderRadius: BorderRadius.circular(18)),
          child: Row(
            children: [
              const IconBadge(icon: 'schedule', color: M3.mint, background: M3.surface, size: 38, radius: 12, iconSize: 18),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('RECOMENDACIÓN', style: TextStyle(color: M3.mint, fontSize: 13, fontWeight: FontWeight.w800)),
                    SizedBox(height: 3),
                    Text('Cinco minutos suelen ser un comienzo fácil de sostener.', style: TextStyle(color: M3.body, fontSize: 14, fontWeight: FontWeight.w600, height: 1.35)),
                  ],
                ),
              ),
            ],
          ),
        ),
        PrimaryAction(label: saving ? 'Guardando...' : 'Continuar', onPressed: saving ? null : save),
        const Text(
          'Tu selección no limita el resto de la biblioteca.',
          textAlign: TextAlign.center,
          style: TextStyle(color: M3.ink, fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );

  Widget _durationCard((int, String, String, String) o) {
    final (minutes, label, description, icon) = o;
    final active = selected == minutes;
    return Semantics(
      button: true,
      selected: active,
      label: '$label, $description',
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() => selected = minutes),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: active ? M3.accentSoft : M3.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: active ? M3.accent : M3.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconBadge(
                    icon: active ? 'check' : icon,
                    color: active ? M3.onAccent : M3.accent,
                    background: active ? M3.accent : M3.surfaceElevated,
                    size: 36,
                    radius: 12,
                    iconSize: 18,
                  ),
                  const Spacer(),
                  if (active)
                    Container(
                      height: 24,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: M3.accentSoft, borderRadius: BorderRadius.circular(12)),
                      child: const Text('ELEGIDO', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(color: M3.ink, fontSize: 18, fontWeight: FontWeight.w800, height: 1.15)),
              const SizedBox(height: 4),
              Text(description, style: const TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w600, height: 1.35)),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingMoodScreen extends StatefulWidget {
  const OnboardingMoodScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<OnboardingMoodScreen> createState() => _OnboardingMoodScreenState();
}

class _OnboardingMoodScreenState extends State<OnboardingMoodScreen> {
  static const options = [
    ('Impulso disponible', 'Quiero avanzar', 'check', Color(0xFF101819)),
    ('Muchos pensamientos', 'Necesito claridad', 'waves', M3.accent),
    ('Energía limitada', 'Quiero empezar suave', 'battery_full', Color(0xFF95D3F3)),
    ('Calma receptiva', 'Puedo profundizar', 'eco', Color(0xFFA8E7CE)),
  ];
  late String selected = options.any((o) => o.$1 == widget.preferences.energy)
      ? widget.preferences.energy
      : options.first.$1;
  bool saving = false;

  Future<void> save({bool standard = false}) async {
    setState(() => saving = true);
    await widget.preferences.saveJourney({'energy': standard ? 'Calma receptiva' : selected});
    await widget.preferences.finishWelcome();
    if (!mounted) return;
    Navigator.pushNamed(context, '/onboarding/reminder');
  }

  @override
  Widget build(BuildContext context) => Celestial(
    tint: const Color(0xFF3C536C),
    child: ScreenScroll(
      gap: 14,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        const _OnbTop(step: 3, total: 3, badge: '3 DE 3'),
        Stack(
          clipBehavior: Clip.none,
          children: [
            const Cover(
              image: 'onb_mood',
              height: 146,
              radius: 22,
              padding: EdgeInsets.zero,
              child: SizedBox.expand(),
            ),
            const Positioned(
              left: 16,
              bottom: 12,
              child: GlassPill(icon: 'star', label: 'RITUAL ADAPTABLE · 5 S'),
            ),
          ],
        ),
        const Text('ELIGE TU PUNTO DE PARTIDA', style: TextStyle(color: M3.accent, fontSize: 12, fontWeight: FontWeight.w800)),
        const Text('¿Cómo está tu energía?', style: TextStyle(color: M3.ink, fontSize: 27, fontWeight: FontWeight.w800, letterSpacing: -0.6, height: 1.15)),
        const Text('Ajustaremos el ritmo de tu primera práctica.', style: TextStyle(color: M3.body, fontSize: 15, fontWeight: FontWeight.w500)),
        for (var i = 0; i < options.length; i += 2)
          Row(
            children: [
              Expanded(child: _moodCard(options[i])),
              const SizedBox(width: 12),
              Expanded(child: _moodCard(options[i + 1])),
            ],
          ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: M3.accentSoft, borderRadius: BorderRadius.circular(19)),
          child: Row(
            children: [
              const IconBadge(icon: 'spa', color: M3.accent, background: M3.surface, size: 44, radius: 14, iconSize: 21),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('TU ENTRADA PERSONALIZADA', style: TextStyle(color: M3.accent, fontSize: 12, fontWeight: FontWeight.w800)),
                    SizedBox(height: 4),
                    Text('Visualización corta para ordenar la atención y elegir un paso posible.', style: TextStyle(color: M3.body, fontSize: 12, fontWeight: FontWeight.w600, height: 1.15)),
                  ],
                ),
              ),
            ],
          ),
        ),
        PrimaryAction(label: saving ? 'Preparando...' : 'Continuar', onPressed: saving ? null : save),
        Center(
          child: TextButton(
            onPressed: saving ? null : () => save(standard: true),
            child: const Text('Usar una entrada estándar', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    ),
  );

  Widget _moodCard((String, String, String, Color) o) {
    final (name, description, icon, color) = o;
    final active = selected == name;
    return Semantics(
      button: true,
      selected: active,
      label: '$name, $description',
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () => setState(() => selected = name),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: active ? M3.accentSoft : M3.surface,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: active ? M3.accent : M3.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconBadge(
                    icon: active ? 'check' : icon,
                    color: active ? M3.onAccent : color,
                    background: active ? M3.accent : M3.surfaceElevated,
                    size: 34,
                    radius: 11,
                    iconSize: 16,
                  ),
                  const Spacer(),
                  if (active)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(color: M3.accent, shape: BoxShape.circle),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(name, style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800, height: 1.15)),
              const SizedBox(height: 3),
              Text(description, style: const TextStyle(color: M3.body, fontSize: 12, fontWeight: FontWeight.w600, height: 1.15)),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingReminderScreen extends StatefulWidget {
  const OnboardingReminderScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<OnboardingReminderScreen> createState() => _OnboardingReminderScreenState();
}

class _OnboardingReminderScreenState extends State<OnboardingReminderScreen> {
  final phone = TextEditingController();
  @override
  void dispose() {
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Celestial(
    tint: const Color(0xFF50475E),
    child: ScreenScroll(
      gap: 14,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        Row(
          children: [
            Semantics(
              button: true,
              label: 'Volver',
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: M3.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: M3.border),
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Glyph('chevron_left', size: 20),
                ),
              ),
            ),
          ],
        ),
        const Cover(
          image: 'onb_reminder',
          height: 146,
          radius: 22,
          padding: EdgeInsets.zero,
          align: Alignment.bottomLeft,
          child: Padding(
            padding: EdgeInsets.only(left: 16, bottom: 12),
            child: Text('OPCIONAL · TÚ TIENES EL CONTROL', style: TextStyle(color: M3.ink, fontSize: 14, fontWeight: FontWeight.w800)),
          ),
        ),
        const Text('UNA INVITACIÓN, NO UNA INTERRUPCIÓN', style: TextStyle(color: M3.accent, fontSize: 12, fontWeight: FontWeight.w800)),
        const Text('¿Quieres un recordatorio?', style: TextStyle(color: M3.ink, fontSize: 27, fontWeight: FontWeight.w800, letterSpacing: -0.6, height: 1.15)),
        const Text('Tú decides a qué hora recibirlo.', style: TextStyle(color: M3.body, fontSize: 16, fontWeight: FontWeight.w500)),
        Row(
          children: const [
            Text('NÚMERO DE CELULAR', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800)),
            Spacer(),
            Text('OPCIONAL', style: TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w800)),
          ],
        ),
        Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: M3.surface,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: M3.border),
          ),
          child: Row(
            children: [
              Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: M3.accentSoft, borderRadius: BorderRadius.circular(10)),
                child: const Text('+55', style: TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 11),
              const SizedBox(width: 1, height: 24, child: ColoredBox(color: M3.border)),
              const SizedBox(width: 11),
              Expanded(
                child: TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(color: M3.ink, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Tu número de celular',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: M3.surfaceElevated, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Glyph('chat_bubble', size: 18, color: M3.accent),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text('ASÍ LLEGARÁ TU RECORDATORIO', style: TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('HOY · 8:00', style: TextStyle(color: M3.muted, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Tu intención tiene un próximo paso · 5 min', style: TextStyle(color: M3.ink, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Abrir práctica →', style: TextStyle(color: M3.accent, fontSize: 15, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        PrimaryAction(label: 'Guardar recordatorio', icon: 'notifications', onPressed: () => Navigator.pushNamed(context, '/onboarding/paywall')),
        Center(
          child: TextButton(
            onPressed: () => Navigator.pushNamed(context, '/onboarding/paywall'),
            child: const Text('Ahora no', style: TextStyle(color: M3.ink, fontSize: 14, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    ),
  );
}

class OnboardingPaywallScreen extends StatefulWidget {
  const OnboardingPaywallScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<OnboardingPaywallScreen> createState() =>
      _OnboardingPaywallScreenState();
}

class _OnboardingPaywallScreenState extends State<OnboardingPaywallScreen> {
  bool annual = true;
  @override
  Widget build(BuildContext context) => Celestial(
    tint: M3.bg,
    child: ScreenScroll(
      gap: 8,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/m3/onb_paywall.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, M3.bg],
                    stops: [.53, 1],
                  ),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: M3.surfaceElevated,
                        foregroundColor: M3.ink,
                        minimumSize: const Size.square(44),
                      ),
                      tooltip: 'Cerrar',
                      onPressed: () =>
                          Navigator.pushNamed(context, '/onboarding/ready'),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ),
                SizedBox(
                  height: (MediaQuery.sizeOf(context).height * .06).clamp(
                    28,
                    68,
                  ),
                ),
                const GlassPill(icon: 'star', label: 'MANTRALIA PREMIUM'),
              ],
            ),
          ],
        ),
        const Text(
          'Tu pausa antes del café',
          style: TextStyle(
            color: Color(0xFFFBFAF6),
            fontSize: 29,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            height: 1.1,
          ),
        ),
        const Text(
          'Elige tu plan y empieza con tres minutos al día.',
          style: TextStyle(
            color: Color(0xFFC6D4D3),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        _planTile(
          title: 'Mensual',
          note: 'Cancela cuando quieras',
          price: '\$9.99 USD',
          period: '/ mes',
          active: !annual,
          onTap: () => setState(() => annual = false),
        ),
        _planTile(
          title: 'Anual',
          note: '≈ \$0.14 USD al día · cobro anual',
          price: '\$49.99 USD',
          period: '/ año',
          badge: 'AHORRA UN 58 %',
          active: annual,
          onTap: () => setState(() => annual = true),
        ),
        Text(
          annual
              ? 'Hoy pagas \$49.99 USD. Se renueva cada año hasta que canceles.'
              : 'Hoy pagas \$9.99 USD. Se renueva cada mes hasta que canceles.',
          style: const TextStyle(
            color: M3.muted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 54),
            textStyle: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
            backgroundColor: M3.gold,
            foregroundColor: M3.onAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          label: Text(
            annual
                ? 'Ver plan anual por \$49.99 USD'
                : 'Ver plan mensual por \$9.99 USD',
            textAlign: TextAlign.center,
          ),
          icon: const Icon(Icons.arrow_forward),
          iconAlignment: IconAlignment.end,
          onPressed: () => Navigator.pushNamed(
            context,
            annual ? '/paywall/anual' : '/paywall/mensual',
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          children: [
            const PaywallBenefits(
              items: [
                'Prácticas según tu intención',
                'Rutas cortas para crear constancia',
                'Registro de elecciones y avances',
              ],
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, '/onboarding/ready'),
              child: const Text('Ahora no'),
            ),
          ],
        ),
        const Text(
          'Términos · Privacidad · Restaurar compra',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: M3.muted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget _planTile({
    required String title,
    required String note,
    required String price,
    required String period,
    String? badge,
    required bool active,
    required VoidCallback onTap,
  }) => Semantics(
    button: true,
    selected: active,
    label: '$title, $price $period, $note',
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 68),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active ? M3.accentSoft : M3.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active ? M3.accent : M3.border,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (badge != null) ...[
                    Text(
                      badge,
                      style: const TextStyle(
                        color: M3.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    title,
                    style: const TextStyle(
                      color: M3.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    note,
                    style: const TextStyle(
                      color: M3.body,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    price,
                    style: const TextStyle(
                      color: M3.ink,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    period,
                    style: const TextStyle(
                      color: M3.body,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? M3.accent : Colors.transparent,
                border: Border.all(
                  color: active ? M3.accent : M3.muted,
                  width: 1.5,
                ),
              ),
              child: active
                  ? const Glyph('check', size: 13, color: M3.onAccent)
                  : null,
            ),
          ],
        ),
      ),
    ),
  );
}

class OnboardingPremiumScreen extends StatelessWidget {
  const OnboardingPremiumScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  Widget build(BuildContext context) => Celestial(
    tint: M3.bg,
    child: ScreenScroll(
      gap: 16,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              height: 418,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/m3/onb_premium.jpg', fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x00101013),
                          Color(0x41101013),
                          Color(0xEB101013),
                        ],
                        stops: [0, 0.4, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MANTRALIA · PRIMERA PRÁCTICA',
                          style: TextStyle(
                            color: M3.body,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tu primera práctica en cinco minutos',
                          style: TextStyle(
                            color: M3.ink,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Text(
          'Puedes probar una práctica breve y explorar la biblioteca.',
          style: TextStyle(
            color: M3.body,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.3,
          ),
        ),
        Panel(
          padding: const EdgeInsets.all(14),
          children: [
            Row(
              children: [
                _premiumMetric('star', M3.gold, '5 min', 'Para empezar'),
                _premiumMetric(
                  'library_books',
                  M3.accent,
                  'Biblioteca',
                  'Explora prácticas',
                ),
                _premiumMetric(
                  'verified_user',
                  M3.mint,
                  'Tú decides',
                  'Control total',
                ),
              ],
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: M3.accentSoft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TU PRIMERA PRÁCTICA',
                style: TextStyle(
                  color: M3.accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Prosperidad consciente · 5 min',
                style: TextStyle(
                  color: M3.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Escucha, elige una intención y termina con una acción.',
                style: TextStyle(
                  color: M3.body,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        PrimaryAction(
          label: 'Elegir mi práctica',
          icon: 'arrow_forward',
          onPressed: () =>
              Navigator.pushReplacementNamed(context, '/onboarding'),
        ),
      ],
    ),
  );

  Widget _premiumMetric(String icon, Color color, String value, String label) =>
      Expanded(
        child: Column(
          children: [
            IconBadge(
              icon: icon,
              color: color,
              background: M3.surfaceElevated,
              size: 36,
              radius: 12,
              iconSize: 18,
            ),
            const SizedBox(height: 7),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: M3.ink,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: M3.body,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
}

class OnboardingReadyScreen extends StatelessWidget {
  const OnboardingReadyScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  Widget build(BuildContext context) => Celestial(
    tint: M3.bg,
    child: ScreenScroll(
      gap: 16,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              height: 382,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/m3/onb_ready.jpg', fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xAB101013),
                          Color(0x00101013),
                          Color(0x00101013),
                          Color(0x77101013),
                        ],
                        stops: [0, 0.28, 0.72, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Text(
          'TU ELECCIÓN YA TIENE FORMA',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: M3.accent,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Text(
          'Tu ritual está listo.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: M3.ink,
            fontSize: 31,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
            height: 1.18,
          ),
        ),
        const Text(
          'Escucha tu intención y elige un primer paso.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: M3.body,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        Row(
          children: [
            for (final (icon, label) in [
              ('star', 'Según tu prioridad'),
              ('schedule', '${preferences.minutes} minutos'),
              ('tune', 'Puedes cambiarlo'),
            ])
              Expanded(
                child: Container(
                  height: 84,
                  margin: EdgeInsets.only(
                    right: label == 'Puedes cambiarlo' ? 0 : 10,
                  ),
                  decoration: BoxDecoration(
                    color: M3.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: M3.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Glyph(icon, color: M3.accent, size: 19),
                      const SizedBox(height: 7),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: M3.body,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: M3.surfaceElevated,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PRÁCTICA RECOMENDADA',
                      style: TextStyle(
                        color: M3.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Prosperidad consciente · 5 min',
                      style: TextStyle(
                        color: M3.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Afirmación guiada + acción elegida',
                      style: TextStyle(
                        color: M3.body,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              IconBadge(
                icon: 'play_arrow',
                color: M3.accent,
                background: M3.surface,
                size: 50,
                radius: 25,
                iconSize: 20,
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'Elegir una meditación según cómo estoy hoy',
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.pushNamed(context, '/checkin'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              decoration: BoxDecoration(
                color: M3.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: M3.border),
              ),
              child: const Row(
                children: [
                  IconBadge(icon: 'tune', size: 38, radius: 13, iconSize: 19),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Elegir según cómo estoy',
                          style: TextStyle(
                            color: M3.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          '2 min · un plan de 7 días a tu medida',
                          style: TextStyle(
                            color: M3.body,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Glyph('chevron_right', size: 18, color: M3.accent),
                ],
              ),
            ),
          ),
        ),
        PrimaryAction(
          label: 'Empezar ahora',
          icon: 'play_arrow',
          onPressed: () async {
            await preferences.finishOnboarding();
            if (context.mounted) {
              final navigator = Navigator.of(context);
              navigator.pushNamedAndRemoveUntil(
                '/first-practice',
                (_) => false,
              );
              navigator.pushNamed('/first-practice/session');
            }
          },
        ),
        const Text(
          'Al terminar, registra lo que resonó en ti y qué paso quieres repetir.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: M3.body,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
        ),
      ],
    ),
  );
}
