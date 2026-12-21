import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';
import 'shell.dart';

class EmotionalSpinScreen extends StatefulWidget {
  const EmotionalSpinScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<EmotionalSpinScreen> createState() => _EmotionalSpinScreenState();
}

class _EmotionalSpinScreenState extends State<EmotionalSpinScreen>
    with SingleTickerProviderStateMixin {
  static const states = [
    ('Neutro', 'Haz una pausa y observa', 'despertar', Icons.spa_outlined),
    ('Energía', 'Lleva tu energía a una acción', 'accion', Icons.bolt_outlined),
    ('Tensión', 'Date un momento para respirar', 'calma_ruido', Icons.air),
    (
      'Claridad',
      'Fíjate en lo que quieres cultivar',
      'oportunidades',
      Icons.wb_sunny_outlined,
    ),
    (
      'Cansancio',
      'Permítete bajar el ritmo',
      'soltar_dia',
      Icons.bedtime_outlined,
    ),
    (
      'Gratitud',
      'Recuerda algo que te sostuvo',
      'gratitud',
      Icons.favorite_border,
    ),
  ];
  static const turn = 2 * math.pi;
  static const sector = turn / 6;
  final random = math.Random();
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1450),
  );
  int selected = 0;
  double angle = 0;
  double? lastTouch;
  double dragDistance = 0;
  bool spinning = false;
  bool saving = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void choose(int index) {
    setState(() {
      selected = index;
      angle = -index * sector;
    });
  }

  Future<void> settle(double target, int index, {required bool coast}) async {
    if (MediaQuery.disableAnimationsOf(context)) {
      choose(index);
      return;
    }
    final animation = Tween(
      begin: angle,
      end: target,
    ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(controller);
    void update() => setState(() => angle = animation.value);
    setState(() => spinning = true);
    animation.addListener(update);
    try {
      await controller
          .animateTo(1, duration: Duration(milliseconds: coast ? 1450 : 300))
          .orCancel;
      if (mounted) choose(index);
    } on TickerCanceled {
      // The screen may close during the animation.
    } finally {
      animation.removeListener(update);
      if (mounted) {
        controller.reset();
        setState(() => spinning = false);
      }
    }
  }

  void spin() {
    if (spinning || saving || lastTouch != null) return;
    final index =
        (selected + 1 + random.nextInt(states.length - 1)) % states.length;
    final delta = (-index * sector - angle) % turn;
    settle(angle + 3 * turn + delta, index, coast: true);
  }

  double bearing(Offset position, double size) {
    final offset = position - Offset(size / 2, size / 2);
    return math.atan2(offset.dy, offset.dx);
  }

  void dragTo(Offset position, double size) {
    if (lastTouch == null) return;
    final point = bearing(position, size);
    final delta = (point - lastTouch! + math.pi) % turn - math.pi;
    lastTouch = point;
    dragDistance += delta.abs();
    setState(() => angle += delta);
  }

  void stopDrag() {
    if (lastTouch == null) return;
    lastTouch = null;
    final slot = dragDistance < .13 ? -selected : (angle / sector).round();
    settle(slot * sector, -slot % states.length, coast: false);
  }

  Future<void> record() async {
    if (spinning || saving || lastTouch != null) return;
    final (name, hint, practiceId, _) = states[selected];
    setState(() => saving = true);
    try {
      await widget.preferences.saveJourney({'energy': hint, 'mood': name});
      if (mounted) {
        Navigator.pushNamed(
          context,
          '/player',
          arguments: practiceById(practiceId),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo registrar tu emoción. Inténtalo de nuevo.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (name, hint, _, _) = states[selected];
    return Celestial(
      tint: const Color(0xFF3C4064),
      child: LayoutBuilder(
        builder: (context, box) {
          final size = math.min(
            box.maxWidth - 40,
            (box.maxHeight - 325).clamp(164.0, 300.0),
          );
          return ScreenScroll(
            gap: 10,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            children: [
              DetailHeader(
                title: 'Cómo me siento',
                actionIcon: 'close',
                actionLabel: 'Cerrar',
                onAction: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  } else {
                    Navigator.pushReplacementNamed(context, '/home');
                  }
                },
              ),
              const PageHeader(
                title: '¿Cómo estás hoy?',
                subtitle: 'Arrastra la rueda o pulsa Girar. Elige la emoción que se acerque a lo que sientes.',
                titleSize: 27,
              ),
              Center(
                child: GestureDetector(
                  key: const ValueKey('emotional-wheel'),
                  dragStartBehavior: DragStartBehavior.down,
                  behavior: HitTestBehavior.opaque,
                  onPanStart: spinning || saving
                      ? null
                      : (details) {
                          dragDistance = 0;
                          lastTouch = bearing(details.localPosition, size);
                        },
                  onPanUpdate: (details) => dragTo(details.localPosition, size),
                  onPanEnd: (_) => stopDrag(),
                  onPanCancel: stopDrag,
                  child: SizedBox.square(
                    dimension: size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.rotate(
                          key: const ValueKey('wheel-rotation'),
                          angle: angle,
                          child: SizedBox.expand(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const RadialGradient(
                                  colors: [
                                    Color(0x51D2CAFF),
                                    Color(0x224C5181),
                                    Color(0x0AD2CAFF),
                                  ],
                                ),
                                border: Border.all(
                                  color: const Color(0xAAE1D8FA),
                                  width: 1.5,
                                ),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: size * .73,
                                    height: size * .73,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0x597D80A6),
                                      ),
                                    ),
                                  ),
                                  for (final (i, mood) in states.indexed)
                                    Transform.translate(
                                      offset:
                                          Offset(
                                            math.sin(i * sector),
                                            -math.cos(i * sector),
                                          ) *
                                          size *
                                          .39,
                                      child: CircleAvatar(
                                        radius: size * .065,
                                        backgroundColor: i == selected
                                            ? M3.accent
                                            : const Color(0xFF2B3450),
                                        foregroundColor: i == selected
                                            ? M3.onAccent
                                            : const Color(0xFFE2DAFF),
                                        child: Transform.rotate(
                                          angle: -angle,
                                          child: Icon(
                                            mood.$4,
                                            size: size * .074,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const Positioned(
                          top: 0,
                          child: Icon(
                            Icons.arrow_drop_down,
                            color: M3.accent,
                            size: 25,
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: spinning || saving ? null : spin,
                          icon: const Icon(Icons.refresh, size: 18),
                          label: Text(spinning ? 'Girando' : 'Girar'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            hint,
                            style: const TextStyle(
                              color: M3.body,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<int>(
                      tooltip: 'Elegir emoción',
                      icon: const Icon(Icons.expand_more, color: M3.accent),
                      enabled: !spinning && !saving,
                      onSelected: choose,
                      itemBuilder: (_) => [
                        for (final (i, mood) in states.indexed)
                          PopupMenuItem(value: i, child: Text(mood.$1)),
                      ],
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: spinning || saving ? null : record,
                child: const Text(
                  'Registrar cómo me siento',
                  textAlign: TextAlign.center,
                ),
              ),
              TextButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/alarm/new'),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Crear un compromiso'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  int page = 0;

  static const pages = [
    [
      ('Pide al\nuniverso', 'Escribe una intención', 'Con diario', 'quick_1', '/wishes'),
      ('Activa tu\nhora espejo', 'Ritual 11:11', '3 min', 'quick_2', '/mirror/mandala'),
      ('Calma para\npensamientos repetitivos', 'Respiración guiada', '5 min', 'plan_baja', 'calma_ruido'),
    ],
    [
      ('Calma al\ndespertar', 'Meditación guiada', '9 min', 'plan_1', 'despertar'),
      ('Ejercicios de\nrespiración', 'Elige un ejercicio', '3–5 min', 'plan_2', '/explore/breathing'),
      ('Soltar el día\npara dormir', 'Relajación guiada', '12 min', 'plan_3', 'soltar_dia'),
    ],
    [
      ('Abrirse\npara recibir', 'Meditación guiada', '8 min', 'practice_featured', 'abrirse'),
      ('Habitar el\nmerecimiento', 'Meditación guiada', '12 min', 'practice_3', 'merecimiento'),
      ('Prosperidad\nen acción', 'Visualización guiada', '7 min', 'practice_4', 'accion'),
    ],
  ];

  void menu({bool guided = false}) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: M3.surface,
    builder: (_) => QuickSheet(preferences: widget.preferences, guided: guided),
  );

  @override
  Widget build(BuildContext context) => Celestial(
    tint: const Color(0xFF3B6260),
    child: ScreenScroll(
      gap: 12,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(
          children: [
            const BackButton(),
            const Expanded(
              child: Text(
                'Mis planes',
                style: TextStyle(color: M3.ink, fontSize: 32, fontWeight: FontWeight.w600, letterSpacing: -1, height: 1),
              ),
            ),
            IconButton.filledTonal(tooltip: 'Acciones rápidas', onPressed: menu, icon: const Icon(Icons.add)),
          ],
        ),
        Row(
          children: [
            Expanded(
              flex: 158,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => menu(guided: true),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: M3.bg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: M3.border),
                  ),
                  child: const Row(
                    children: [
                      Expanded(child: Text('Categorías', style: TextStyle(color: M3.ink, fontSize: 13.5, fontWeight: FontWeight.w700))),
                      Glyph('tune', size: 18),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 230,
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: M3.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: M3.border),
                ),
                child: Row(
                  children: [
                    const Expanded(child: Text('3 experiencias', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w700))),
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: M3.accent, shape: BoxShape.circle, border: Border.all(color: M3.border)),
                      child: Text('${page + 1}/3', style: const TextStyle(color: M3.onAccent, fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        for (final row in pages[page])
          Semantics(
            button: true,
            label: '${row.$1.replaceAll('\n', ' ')}, ${row.$2}, ${row.$3}',
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () {
                final target = row.$5;
                if (target.startsWith('/')) {
                  Navigator.pushNamed(context, target, arguments: target == '/mirror/mandala' ? 11 : null);
                } else {
                  Navigator.pushNamed(context, '/player', arguments: practiceById(target));
                }
              },
              child: Container(
                constraints: const BoxConstraints(minHeight: 140),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: M3.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: M3.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(row.$1, style: const TextStyle(color: M3.ink, fontSize: 18.5, fontWeight: FontWeight.w600, height: 1.02, letterSpacing: -0.3)),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(row.$2, style: const TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w500)),
                                const SizedBox(height: 6),
                                Container(
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(color: Color(0xFFC4E4BD), shape: BoxShape.circle),
                                  child: const Glyph('play_arrow', color: Color(0xFF142C23), size: 22),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.asset('assets/m3/${row.$4}.jpg', width: 142, height: 116, fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            height: 24,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: M3.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: M3.border),
                            ),
                            child: Text(row.$3, style: const TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        Semantics(
          button: true,
          label: 'Programas guiados: Deja de ser tú y Método Silva',
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.pushNamed(context, '/programs'),
            child: Container(
              constraints: const BoxConstraints(minHeight: 62),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              decoration: BoxDecoration(
                color: M3.bg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: M3.border),
              ),
              child: const Row(
                children: [
                  IconBadge(icon: 'self_improvement', color: Colors.white, background: Color(0x2EFFFFFF), size: 38, radius: 19, iconSize: 19),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Programas guiados', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                        SizedBox(height: 3),
                        Text('Deja de ser tú  ·  Método Silva', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  Glyph('arrow_forward', size: 18),
                ],
              ),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(child: _quickLink(context, 'send', 'Peticiones', '/requests')),
            const SizedBox(width: 8),
            Expanded(child: _quickLink(context, 'schedule', 'Afirmaciones', '/mirror/affirmations')),
            const SizedBox(width: 8),
            Expanded(child: _quickLink(context, 'repeat', 'Frecuencias', '/frequencies')),
          ],
        ),
        Row(
          children: [
            Expanded(child: _quickLink(context, 'monitor_heart', 'Ansiedad y estrés', '/anxiety')),
            const SizedBox(width: 8),
            Expanded(child: _quickLink(context, 'schedule', 'Horas espejo', '/mirror')),
            const SizedBox(width: 8),
            Expanded(child: _quickLink(context, 'book', 'Mis reflexiones', '/reflections')),
          ],
        ),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xD9101819),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: M3.border),
          ),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: 'Página anterior',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => page = (page + 2) % 3),
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: M3.surfaceElevated, shape: BoxShape.circle),
                    child: const Glyph('chevron_left', size: 17),
                  ),
                ),
              ),
              const Spacer(),
              for (var i = 0; i < 3; i++) ...[
                Semantics(
                  button: true,
                  selected: page == i,
                  label: 'Página ${i + 1}',
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() => page = i),
                    child: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: page == i ? M3.accent : Colors.transparent,
                        border: Border.all(color: M3.border),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(color: page == i ? M3.onAccent : M3.body, fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
                if (i < 2) const SizedBox(width: 7),
              ],
              const Spacer(),
              Semantics(
                button: true,
                label: 'Página siguiente',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => page = (page + 1) % 3),
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: M3.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: M3.border),
                    ),
                    child: const Glyph('chevron_right', size: 18, color: M3.accent),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _quickLink(BuildContext context, String icon, String label, String route) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: M3.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: M3.border),
        ),
        child: Row(
          children: [
            Glyph(icon, size: 14, color: M3.accent),
            const SizedBox(width: 7),
            Expanded(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    ),
  );
}

class MirrorHoursScreen extends StatelessWidget {
  const MirrorHoursScreen({super.key, required this.preferences});
  final Preferences preferences;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: preferences,
    builder: (context, _) {
      final large = MediaQuery.textScalerOf(context).scale(16) > 20;
      final active = preferences.mirrorActive;
      const featured = ['08:08', '11:11', '12:12', '22:22'];
      const images = {
        '08:08': 'espejo_0808',
        '11:11': 'espejo_1111',
        '12:12': 'espejo_1212',
        '22:22': 'espejo_2222',
      };
      return Celestial(
        tint: const Color(0xFF1B3638),
        child: Column(
          children: [
            Expanded(
              child: ScreenScroll(
                gap: 12,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  DetailHeader(
                    title: 'Horas espejo',
                    actionIcon: 'notifications',
                    actionLabel: 'Atajos y avisos',
                    onAction: () => Navigator.pushNamed(context, '/mirror/reminders'),
                  ),
                  const Column(
                    children: [
                      Text(
                        '24 SEÑALES · 30 DÍAS',
                        style: TextStyle(
                          color: M3.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.6,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        '¿Qué señal viste hoy?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: M3.ink,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Elige una hora, una intención y un paso para hoy.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: M3.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                  _NextMirror(preferences),
                  Flex(
                    direction: large ? Axis.vertical : Axis.horizontal,
                    crossAxisAlignment: large ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
                    children: [
                      _stat(large, 'notifications', '${active.length}', 'activas'),
                      const SizedBox(width: 8, height: 8),
                      _stat(
                        large,
                        'star',
                        '${(preferences.journey['mandala_entries'] as List?)?.length ?? 0}',
                        'rituales',
                      ),
                      const SizedBox(width: 8, height: 8),
                      _stat(
                        large,
                        'local_fire_department',
                        '${preferences.journeyCount('mirrorStreak')} días',
                        'racha',
                      ),
                    ],
                  ),
                  SectionTitle('PETICIONES PARA TODAS LAS HORAS', trailing: '${active.length} activas'),
                  for (var i = 0; i < featured.length; i += 2)
                    Row(
                      children: [
                        Expanded(
                          child: _mirrorCard(
                            context,
                            featured[i],
                            images[featured[i]]!,
                            active.contains(featured[i]),
                          ),
                        ),
                        const SizedBox(width: 8, height: 8),
                        Expanded(
                          child: _mirrorCard(
                            context,
                            featured[i + 1],
                            images[featured[i + 1]]!,
                            active.contains(featured[i + 1]),
                          ),
                        ),
                      ],
                    ),
                  Panel(
                    children: [
                      for (final (title, route) in const [
                        ('Las 24 horas', '/mirror/hours'),
                        ('Seis rituales', '/mirror/rituals'),
                        ('Biblioteca mensual', '/mirror/month'),
                        ('Atajos y avisos', '/mirror/reminders'),
                        ('Afirmaciones por hora', '/mirror/affirmations'),
                      ])
                        ListRow(
                          icon: 'schedule',
                          title: title,
                          subtitle: 'Horas espejo',
                          onTap: () => Navigator.pushNamed(context, route),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            TabBarM3(
              index: 2,
              onSelect: (i) => Navigator.pushNamedAndRemoveUntil(
                context,
                const ['/home', '/practices', '/signals', '/profile'][i],
                (_) => false,
              ),
              onQuick: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: M3.surface,
                builder: (_) => QuickSheet(preferences: preferences),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _stat(bool large, String icon, String value, String label) {
    final card = Container(
      constraints: const BoxConstraints(minHeight: 68),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: M3.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: M3.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Glyph(icon, color: M3.accent, size: 16),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800),
                ),
                Text(
                  label,
                  style: const TextStyle(color: M3.muted, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return large ? card : Expanded(child: card);
  }

  Widget _mirrorCard(BuildContext context, String time, String image, bool isActive) {
    final hour = mirrorHourFor(time);
    return Semantics(
      button: true,
      label: '$time, ${hour.headline}',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed(context, '/mirror/mandala', arguments: mirrorHours.indexOf(hour)),
        child: Cover(
          image: image,
          height: MediaQuery.textScalerOf(context).scale(16) > 20 ? null : 110,
          radius: 16,
          padding: const EdgeInsets.all(9),
          borderColor: isActive ? M3.accent : M3.border,
          gradient: const [Color(0xBC101013), Color(0x84101013), Color(0xE8101013)],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                time,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              const SizedBox(height: 26),
              Text(
                hour.headline,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

({int hour, int minutes}) nextPause(DateTime now, List<int> hours) {
  DateTime? next;
  int chosen = 0;
  for (final h in hours.isEmpty ? List.generate(24, (i) => i) : hours) {
    var at = DateTime(now.year, now.month, now.day, h, h);
    if (!at.isAfter(now)) {
      at = DateTime(now.year, now.month, now.day + 1, h, h);
    }
    if (next == null || at.isBefore(next)) {
      next = at;
      chosen = h;
    }
  }
  return (hour: chosen, minutes: (next!.difference(now).inMilliseconds / 60000).ceil());
}

class _NextMirror extends StatelessWidget {
  const _NextMirror(this.preferences);
  final Preferences preferences;

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: Stream.periodic(const Duration(minutes: 1), (i) => i),
    builder: (context, _) {
      final saved = preferences.mirrorShortcuts;
      final pause = nextPause(
        DateTime.now(),
        saved.isNotEmpty
            ? saved
            : [
                for (final (i, h) in mirrorHours.indexed)
                  if (preferences.mirrorActive.contains(h.time)) i,
              ],
      );
      final hour = mirrorHours[pause.hour];
      final minutes = pause.minutes;
      final remaining = minutes < 60 ? '$minutes MIN' : '${minutes ~/ 60} H ${minutes % 60} MIN';
      return Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => Navigator.pushNamed(context, '/mirror/mandala', arguments: pause.hour),
          child: Cover(
            image: 'mirror_hero',
            height: MediaQuery.textScalerOf(context).scale(16) > 20 ? null : 260,
            padding: const EdgeInsets.all(14),
            borderColor: M3.accent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runSpacing: 6,
                  children: [
                    const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: GlassPill(icon: 'star', label: 'PRÓXIMA PAUSA'),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: GlassPill(icon: 'timer', label: 'EN $remaining'),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hour.time,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 39,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hour.headline,
                      style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class MirrorAffirmationsScreen extends StatefulWidget {
  const MirrorAffirmationsScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<MirrorAffirmationsScreen> createState() => _MirrorAffirmationsScreenState();
}

class _MirrorAffirmationsScreenState extends State<MirrorAffirmationsScreen> {
  String selected = '11:11';

  @override
  Widget build(BuildContext context) {
    final hour = mirrorHourFor(selected);
    final isActive = widget.preferences.mirrorActive.contains(selected);
    return Celestial(
      tint: const Color(0xFF684D47),
      child: ScreenScroll(
        gap: 14,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          DetailHeader(title: 'Horas espejo', actionIcon: 'close', onAction: () => Navigator.pop(context)),
          const Text(
            '¿Qué hora viste?',
            style: TextStyle(color: M3.ink, fontSize: 32, fontWeight: FontWeight.w600, letterSpacing: -1, height: 1),
          ),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: M3.bg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: M3.border),
                  ),
                  child: const Row(
                    children: [
                      Expanded(child: Text('Horas espejo', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w700))),
                      Glyph('schedule', size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: M3.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: M3.border),
                ),
                child: const Row(
                  children: [
                    Text('24 significados', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w700)),
                    SizedBox(width: 8),
                    IconBadge(icon: 'star', color: M3.onAccent, background: Color(0xFF2F5CE0), size: 28, radius: 14, iconSize: 13),
                  ],
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: M3.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: M3.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(selected, style: const TextStyle(color: M3.body, fontSize: 32, fontWeight: FontWeight.w600, height: 1)),
                      const SizedBox(height: 6),
                      Text(hour.affirmation, style: const TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w500, height: 1.25)),
                      const SizedBox(height: 8),
                      Semantics(
                        button: true,
                        label: isActive ? 'Desactivar $selected' : 'Activar $selected',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () async {
                            await widget.preferences.toggleMirrorHour(selected);
                            if (mounted) setState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                            decoration: BoxDecoration(
                              color: M3.accentSoft,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: M3.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Glyph('star', size: 14),
                                const SizedBox(width: 7),
                                Text(isActive ? 'Activo' : 'Activar', style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(21),
                  child: Image.asset('assets/m3/mirror_affirm.jpg', width: 142, height: 142, fit: BoxFit.cover),
                ),
              ],
            ),
          ),
          const Text('Selecciona la hora que viste', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w600)),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: [
              for (final h in mirrorHours)
                Semantics(
                  button: true,
                  selected: selected == h.time,
                  label: h.time,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(13),
                    onTap: () => setState(() => selected = h.time),
                    child: Container(
                      width: 70,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected == h.time ? M3.bg : M3.surface,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: selected == h.time ? M3.accent : M3.border),
                      ),
                      child: Text(
                        h.time,
                        style: TextStyle(
                          color: M3.ink,
                          fontSize: 13,
                          fontWeight: selected == h.time ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class SilvaHubScreen extends StatelessWidget {
  const SilvaHubScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  Widget build(BuildContext context) {
    final done = preferences.journeyCount('silva');
    return Celestial(
      tint: const Color(0xFF3C536C),
      child: ScreenScroll(
        gap: 20,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          DetailHeader(title: 'Método Silva', actionIcon: 'close', onAction: () => Navigator.pop(context)),
          Cover(
            image: 'silva_hero',
            height: 278,
            padding: const EdgeInsets.all(16),
            borderColor: M3.mint,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: GlassPill(icon: 'star', label: 'INSPIRADO EN JOSÉ SILVA'),
                ),
                const SizedBox(height: 44),
                const Text(
                  'Tu pantalla mental',
                  style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w800, height: 1.04, letterSpacing: -0.5),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sesión 6 · Visualización guiada · 12 min',
                  style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    button: true,
                    label: 'Preparar mi imagen',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => Navigator.pushNamed(context, '/silva/visual'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: M3.bg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: M3.line),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Glyph('play_arrow', size: 15),
                            SizedBox(width: 7),
                            Text('Preparar mi imagen', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Panel(
            padding: const EdgeInsets.all(12),
            radius: 19,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('TU PROGRESO', style: TextStyle(color: M3.muted, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1.4))),
                  Text('$done de 10 prácticas', style: const TextStyle(color: M3.mint, fontSize: 13, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  minHeight: 7,
                  value: done / 10,
                  backgroundColor: M3.border,
                  valueColor: const AlwaysStoppedAnimation(M3.accent),
                ),
              ),
              const SizedBox(height: 8),
              const Text('Siguiente: tu pantalla mental', style: TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(
                'PRÁCTICAS GUIADAS',
                trailing: 'Ver las 10 sesiones  →',
                onTrailing: () => Navigator.pushNamed(context, '/program/silva'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _silvaCard(context, 'Nivel Alfa', 'Relajación 3–1', 'neurology', M3.mint),
                  const SizedBox(width: 8),
                  _silvaCard(context, 'Técnica espejo', 'Ensayo del futuro', 'visibility', M3.accent),
                  const SizedBox(width: 8),
                  _silvaCard(context, 'Pantalla visual', 'Imagen + intención', 'image', M3.gold),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: M3.surfaceElevated,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: M3.border),
            ),
            child: const Row(
              children: [
                IconBadge(icon: 'star', color: M3.mint, background: M3.mintSoft, size: 40, iconSize: 18),
                SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Constancia antes que intensidad', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800)),
                      SizedBox(height: 2),
                      Text('Repite una práctica corta durante 7 días.', style: TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          PrimaryAction(
            label: 'Ver las 10 sesiones',
            onPressed: () => Navigator.pushNamed(context, '/program/silva'),
          ),
        ],
      ),
    );
  }

  Widget _silvaCard(BuildContext context, String title, String subtitle, String icon, Color color) => Expanded(
    child: Semantics(
      button: true,
      label: '$title, $subtitle',
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.pushNamed(context, '/silva/visual'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 106),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: M3.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: M3.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(icon: icon, color: color, size: 36, radius: 12, iconSize: 19),
              const SizedBox(height: 6),
              Text(title, style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: M3.muted, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    ),
  );
}

class SilvaVisualScreen extends StatefulWidget {
  const SilvaVisualScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<SilvaVisualScreen> createState() => _SilvaVisualScreenState();
}

class _SilvaVisualScreenState extends State<SilvaVisualScreen> {
  late final controller = TextEditingController(text: widget.preferences.silvaScene);
  bool saved = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Celestial(
    tint: const Color(0xFF50475E),
    child: ScreenScroll(
      gap: 20,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        DetailHeader(title: 'Método Silva', actionIcon: 'close', onAction: () => Navigator.pop(context)),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('SESIÓN 6 DE 10 · MÉTODO SILVA', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
            SizedBox(height: 5),
            Text('Prepara tu pantalla mental', style: TextStyle(color: M3.ink, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5, height: 1.05)),
            SizedBox(height: 5),
            Text('Elige una imagen y describe una acción concreta que quieras ensayar.', style: TextStyle(color: M3.ink, fontSize: 14, fontWeight: FontWeight.w500, height: 1.35)),
          ],
        ),
        Cover(
          image: 'silva_visual',
          height: 276,
          padding: const EdgeInsets.all(12),
          borderColor: M3.mint,
          align: Alignment.topLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const GlassPill(icon: 'image', label: 'TU YO FUTURO'),
                  const Spacer(),
                  const IconBadge(icon: 'edit_note', size: 34, radius: 17, iconSize: 15),
                ],
              ),
              const Spacer(),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: M3.surface, borderRadius: BorderRadius.circular(18)),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Glyph('upload', size: 15),
                      SizedBox(width: 7),
                      Text('Cambiar imagen', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: M3.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: M3.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('¿QUÉ QUIERES IMAGINAR?', style: TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1)),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                maxLines: 4,
                maxLength: 280,
                style: const TextStyle(color: M3.ink, fontSize: 14, fontWeight: FontWeight.w500, height: 1.45),
                decoration: const InputDecoration(
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  counterStyle: TextStyle(color: M3.muted, fontSize: 13),
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const Text('Sé concreto y escribe en presente.', style: TextStyle(color: M3.muted, fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(color: M3.surfaceElevated, borderRadius: BorderRadius.circular(16)),
          child: const Row(
            children: [
              Glyph('lock', color: M3.mint, size: 17),
              SizedBox(width: 9),
              Expanded(child: Text('Puedes cambiar la escena al repetir.', style: TextStyle(color: M3.body, fontSize: 14, fontWeight: FontWeight.w600))),
            ],
          ),
        ),
        if (saved) const Text('Escena guardada.', style: TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w700)),
        PrimaryAction(
          label: 'Guardar y empezar · 12 min',
          icon: 'check',
          onPressed: () async {
            await widget.preferences.saveVisualScene(controller.text.trim());
            if (!mounted) return;
            setState(() => saved = true);
            if (context.mounted) {
              Navigator.pushNamed(context, '/silva/player', arguments: 5);
            }
          },
        ),
      ],
    ),
  );
}

class ProgramsExploreScreen extends StatelessWidget {
  const ProgramsExploreScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  Widget build(BuildContext context) {
    final done = preferences.journeyCount('deja').clamp(0, 28);
    final nextDeja = done == 28 ? null : dispensaWeeks[done ~/ 7].days[done % 7];
    final silvaDone = preferences.silvaCompleted;
    final nextSilva = silvaSessions.where((s) => !silvaDone.contains(s.day)).firstOrNull;
    return Celestial(
      tint: const Color(0xFF316669),
      child: ScreenScroll(
        gap: 18,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          DetailHeader(title: 'MIS PLANES', actionIcon: 'close', onAction: () => Navigator.pop(context)),
          const PageHeader(
            title: 'Programas guiados',
            subtitle: 'Elige una práctica para retomar hoy.',
          ),
          _ProgramCard(
            image: 'program_deja',
            source: 'Inspirado en Joe Dispenza',
            title: 'Deja de ser tú',
            progress: '$done de 28 prácticas',
            next: nextDeja == null
                ? 'Ver mi recorrido'
                : '${nextDeja.title} · ${nextDeja.minutes} min',
            accent: M3.accent,
            onOpenProgram: () => Navigator.pushNamed(context, '/program/deja'),
            onNext: () => Navigator.pushNamed(
              context,
              nextDeja == null ? '/program/deja/completed' : '/program/deja/player',
              arguments: done,
            ),
            completed: nextDeja == null,
          ),
          _ProgramCard(
            image: 'program_silva',
            source: 'Inspirado en José Silva',
            title: 'Método Silva',
            progress: '${silvaDone.length} de 10 sesiones',
            next: nextSilva == null
                ? 'Ver mi recorrido'
                : '${nextSilva.title} · ${nextSilva.minutes} min',
            accent: M3.gold,
            onOpenProgram: () => Navigator.pushNamed(context, '/silva'),
            onNext: () => Navigator.pushNamed(
              context,
              nextSilva == null ? '/silva/completed' : '/silva/player',
              arguments: nextSilva == null ? null : nextSilva.day - 1,
            ),
            completed: nextSilva == null,
          ),
        ],
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({
    required this.image,
    required this.source,
    required this.title,
    required this.progress,
    required this.next,
    required this.accent,
    required this.onOpenProgram,
    required this.onNext,
    required this.completed,
  });
  final String image, source, title, progress, next;
  final Color accent;
  final VoidCallback onOpenProgram, onNext;
  final bool completed;

  @override
  Widget build(BuildContext context) => Material(
    color: M3.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(26),
      side: const BorderSide(color: M3.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: 'Ver programa $title',
          child: InkWell(
            onTap: onOpenProgram,
            child: Cover(
              image: image,
              height: 218,
              radius: 0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(source, style: TextStyle(color: accent, fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(title, style: const TextStyle(color: Color(0xFFF7F5F2), fontSize: 32, fontWeight: FontWeight.w800, height: 1.1)),
                ],
              ),
            ),
          ),
        ),
        Semantics(
          button: true,
          label: completed ? 'Ver mi recorrido en $title' : 'Empezar $next',
          child: InkWell(
            onTap: onNext,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(progress, style: TextStyle(color: accent, fontSize: 15, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(next, style: const TextStyle(color: M3.ink, fontSize: 16, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconBadge(
                    icon: completed ? 'arrow_forward' : 'play_arrow',
                    color: M3.onAccent,
                    background: accent,
                    size: 48,
                    radius: 24,
                    iconSize: 28,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
