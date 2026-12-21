import 'dart:async';

import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';

enum PracticeMode { meditation, paced, abdominal, natural }

class GuidedSession {
  const GuidedSession(
    this.title,
    this.subtitle,
    this.minutes,
    this.art, {
    this.mode = PracticeMode.meditation,
    this.alternateMinutes,
    this.route,
    this.instructions,
  });

  final String title, subtitle, art;
  final int minutes;
  final int? alternateMinutes;
  final PracticeMode mode;
  final String? route;
  final List<String>? instructions;

  bool get breathing => mode != PracticeMode.meditation;

  List<String> get steps =>
      instructions ??
      switch (mode) {
        PracticeMode.paced => const [
          'Suelta los hombros y apoya los pies.',
          'Inhala por la nariz durante 5 segundos.',
          'Exhala suavemente durante 5 segundos.',
        ],
        PracticeMode.abdominal => const [
          'Apoya una mano sobre el abdomen.',
          'Nota cómo se eleva al inhalar.',
          'Suelta el aire suavemente.',
        ],
        PracticeMode.natural => const [
          'Apoya los pies y relaja los hombros.',
          'Observa cómo entra y sale el aire.',
          'Mantén un ritmo cómodo para ti.',
        ],
        PracticeMode.meditation => const [
          'Busca una postura cómoda.',
          'Cierra los ojos o baja la mirada.',
          'Deja que el aire salga despacio.',
        ],
      };
}

const shelfMeditations = [
  GuidedSession(
    'Aquí y ahora',
    'Atención plena',
    3,
    'entry_meditate',
    alternateMinutes: 8,
  ),
  GuidedSession('Explora tu cuerpo', 'Recorrido corporal', 6, 'onb_practice'),
  GuidedSession('Bajo la luna', 'Descanso nocturno', 12, 'lunar_hero'),
];

const shelfBreathing = [
  GuidedSession(
    'Pausa con las nubes',
    'Ritmo suave · 5 + 5 s',
    5,
    'onb_clarity',
    mode: PracticeMode.paced,
  ),
  GuidedSession(
    'Olas del abdomen',
    'Respiración abdominal',
    3,
    'onb_pause',
    mode: PracticeMode.abdominal,
  ),
  GuidedSession(
    'A tu propio ritmo',
    'Respiración natural',
    4,
    'signals_hero',
    mode: PracticeMode.natural,
  ),
];

const shelfPractices = [
  GuidedSession(
    'Soltar la tensión',
    'Estrés',
    3,
    'plan_baja',
    route: '/pause/stress',
  ),
  GuidedSession(
    'Volver al presente',
    'Ansiedad',
    4,
    'practice_1',
    route: '/pause/anxiety',
  ),
  GuidedSession(
    '18:18 · Reconectar',
    'Horas espejo',
    2,
    'espejo_0808',
    route: '/pause/reconnect',
  ),
  GuidedSession(
    'El curso del agua',
    'Tao',
    5,
    'lunar_hero',
    route: '/pause/water',
  ),
  GuidedSession(
    'Lo que te da vida',
    'Ikigai',
    6,
    'plan_1',
    route: '/pause/ikigai',
  ),
];

/// Colecciones de prácticas, respiración y meditación (SZby5, D0m9dQ, ESpmF).
class PracticeShelfScreen extends StatefulWidget {
  const PracticeShelfScreen({
    super.key,
    required this.title,
    required this.items,
  });
  final String title;
  final List<GuidedSession> items;

  @override
  State<PracticeShelfScreen> createState() => _PracticeShelfScreenState();
}

class _PracticeShelfScreenState extends State<PracticeShelfScreen> {
  int first = 0;

  @override
  Widget build(BuildContext context) => _ImmersivePage(
    builder: (context, height) {
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final perPage = height >= 640 && scale <= 1.35 ? 3 : 2;
      final pages = (widget.items.length / perPage).ceil();
      final page = (first ~/ perPage).clamp(0, pages - 1);
      final rowHeight = (height * .20).clamp(102.0, 178.0);
      return [
        DetailHeader(title: widget.title),
        for (final item in widget.items.skip(page * perPage).take(perPage))
          if (identical(widget.items, shelfMeditations) &&
              identical(item, shelfMeditations.first) &&
              height >= 680 &&
              scale <= 1.25)
            _MeditationCover(item: item, height: height * .34)
          else
            _SessionTile(item: item, height: rowHeight),
        if (pages > 1)
          PageStepper(
            page: page,
            total: pages,
            onChanged: (value) => setState(() => first = value * perPage),
          ),
        if (widget.items == shelfBreathing)
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/explore/moment'),
            child: const Text('Más prácticas'),
          ),
      ];
    },
  );
}

class _MeditationCover extends StatelessWidget {
  const _MeditationCover({required this.item, required this.height});
  final GuidedSession item;
  final double height;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    borderRadius: BorderRadius.circular(24),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () =>
          Navigator.pushNamed(context, '/immersive/prepare', arguments: item),
      child: Cover(
        image: item.art,
        height: height,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${item.subtitle} · ${item.minutes} u ${item.alternateMinutes} min',
                    style: const TextStyle(color: M3.body),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const IconBadge(icon: 'play_arrow', size: 44, radius: 22),
          ],
        ),
      ),
    ),
  );
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.item, required this.height});
  final GuidedSession item;
  final double height;

  @override
  Widget build(BuildContext context) => Material(
    color: M3.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: const BorderSide(color: M3.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        item.route ?? '/immersive/prepare',
        arguments: item.route == null ? item : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${item.subtitle} · ${item.minutes} min',
                    style: const TextStyle(color: M3.muted),
                  ),
                  const IconBadge(
                    icon: 'play_arrow',
                    size: 32,
                    radius: 16,
                    iconSize: 17,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Image.asset(
                'assets/m3/${item.art}.jpg',
                width: (height * .82).clamp(76, 136),
                height: height - 24,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ImmersivePage extends StatelessWidget {
  const _ImmersivePage({required this.builder});
  final List<Widget> Function(BuildContext, double) builder;

  @override
  Widget build(BuildContext context) => Celestial(
    tint: const Color(0xFF263848),
    child: LayoutBuilder(
      builder: (context, box) => ScreenScroll(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        gap: box.maxHeight >= 760 ? 16 : 10,
        children: builder(context, box.maxHeight),
      ),
    ),
  );
}

/// Preparación de las prácticas (UH1iW, Il0rT).
class ImmersivePrepareScreen extends StatefulWidget {
  const ImmersivePrepareScreen({super.key, required this.item});
  final GuidedSession item;

  @override
  State<ImmersivePrepareScreen> createState() => _ImmersivePrepareScreenState();
}

class _ImmersivePrepareScreenState extends State<ImmersivePrepareScreen> {
  late int minutes = widget.item.minutes;

  @override
  Widget build(BuildContext context) => _ImmersivePage(
    builder: (context, height) {
      final item = widget.item;
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      return [
        DetailHeader(title: item.breathing ? 'Respiración' : 'Meditación'),
        Cover(
          image: item.art,
          height: (height * (scale > 1.25 ? .22 : .33)).clamp(140.0, 310.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                item.subtitle,
                style: const TextStyle(
                  color: M3.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  height: 1.12,
                ),
              ),
            ],
          ),
        ),
        if (item.alternateMinutes case final alternate?)
          Wrap(
            spacing: 8,
            children: [
              for (final duration in [item.minutes, alternate])
                ChoiceChip(
                  label: Text('$duration min'),
                  selected: minutes == duration,
                  onSelected: (_) => setState(() => minutes = duration),
                ),
            ],
          ),
        if (item.breathing)
          const Text(
            'Respira a un ritmo cómodo. Si te mareas, para y respira normalmente.',
            style: TextStyle(color: M3.muted, fontSize: 15),
          ),
        SectionTitle(
          item.mode == PracticeMode.paced
              ? 'Un ciclo de 10 segundos'
              : 'Prepárate',
        ),
        Panel(
          children: [
            for (final (index, step) in item.steps.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 34,
                      child: Text(
                        '0${index + 1}',
                        style: const TextStyle(
                          color: M3.accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(step, style: const TextStyle(fontSize: 15)),
                    ),
                  ],
                ),
              ),
          ],
        ),
        PrimaryAction(
          label: item.breathing
              ? 'Empezar a respirar · $minutes min'
              : 'Empezar · $minutes min',
          icon: 'play_arrow',
          onPressed: () => Navigator.pushReplacementNamed(
            context,
            '/immersive/player',
            arguments: (item, minutes),
          ),
        ),
      ];
    },
  );
}

/// Reproductor inmersivo (s80v5O, Nkb3x, K71Ur, BUsAB).
class ImmersivePlayerScreen extends StatefulWidget {
  const ImmersivePlayerScreen({
    super.key,
    required this.preferences,
    required this.item,
    required this.minutes,
  });
  final Preferences preferences;
  final GuidedSession item;
  final int minutes;

  @override
  State<ImmersivePlayerScreen> createState() => _ImmersivePlayerScreenState();
}

class _ImmersivePlayerScreenState extends State<ImmersivePlayerScreen> {
  Timer? _timer;
  int _seconds = 0;
  bool _finishing = false;

  int get total => widget.minutes * 60;
  bool get playing => _timer?.isActive ?? false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    final elapsedBeforeResume = _seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(
        () => _seconds = (elapsedBeforeResume + timer.tick).clamp(0, total),
      );
      if (_seconds >= total) {
        _stop();
        unawaited(_finish(completed: true));
      }
    });
  }

  void _stop() {
    _timer?.cancel();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  Future<void> _finish({required bool completed}) async {
    if (_finishing) return;
    setState(() => _finishing = true);
    _stop();
    if (completed) {
      try {
        await widget.preferences.markJourney(
          'practices',
          text: widget.item.title,
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo registrar la práctica.')),
        );
        setState(() => _finishing = false);
        return;
      }
    }
    if (mounted) {
      Navigator.pushReplacementNamed(
        context,
        '/immersive/close',
        arguments: (widget.item, widget.minutes, completed),
      );
    }
  }

  String clock(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => _ImmersivePage(
    builder: (context, height) {
      final item = widget.item;
      final paced = item.mode == PracticeMode.paced;
      final inhale = _seconds % 10 < 5;
      final cycle = (_seconds ~/ 10 + 1).clamp(1, total ~/ 10);
      final artHeight = (height * .36).clamp(125.0, 320.0);
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      return [
        DetailHeader(title: item.title),
        Cover(
          image: item.art,
          height: artHeight,
          padding: const EdgeInsets.all(12),
          child: paced
              ? Center(
                  child: AnimatedScale(
                    scale: inhale ? .78 : 1,
                    duration: reduceMotion || !playing
                        ? Duration.zero
                        : const Duration(seconds: 2),
                    child: Container(
                      width: artHeight * .78,
                      height: artHeight * .78,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: M3.accent.withValues(alpha: .08),
                        border: Border.all(color: M3.accent, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: M3.accent.withValues(alpha: .26),
                            blurRadius: 24,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        if (paced) ...[
          Text(
            'Ciclo $cycle de ${total ~/ 10}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: M3.accent,
              fontWeight: FontWeight.w800,
            ),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              inhale ? 'Inhala' : 'Exhala',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 38,
                height: 1.12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            inhale
                ? 'Toma aire suavemente por la nariz.'
                : 'Deja salir el aire sin forzar.',
            textAlign: TextAlign.center,
          ),
        ] else
          Text(
            item.steps[(_seconds * item.steps.length ~/ total).clamp(
              0,
              item.steps.length - 1,
            )],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        LinearProgressIndicator(
          value: _seconds / total,
          semanticsLabel: 'Progreso de la práctica',
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(clock(_seconds)),
            Text('−${clock(total - _seconds)}'),
          ],
        ),
        Center(
          child: IconButton.filled(
            tooltip: playing ? 'Pausar' : 'Reanudar',
            onPressed: _finishing || _seconds >= total
                ? null
                : () => setState(() {
                    if (playing) {
                      _stop();
                    } else {
                      _start();
                    }
                  }),
            iconSize: 32,
            icon: Icon(playing ? Icons.pause : Icons.play_arrow),
          ),
        ),
        TextButton(
          onPressed: _finishing
              ? null
              : () => _finish(completed: _seconds >= total),
          child: Text(
            _seconds >= total ? 'Registrar práctica' : 'Terminar práctica',
          ),
        ),
      ];
    },
  );
}

/// Cierre de meditaciones y respiración (EmKI4, aAuck).
class ImmersiveCloseScreen extends StatelessWidget {
  const ImmersiveCloseScreen({
    super.key,
    required this.item,
    required this.minutes,
    required this.completed,
  });
  final GuidedSession item;
  final int minutes;
  final bool completed;

  @override
  Widget build(BuildContext context) => _ImmersivePage(
    builder: (context, height) => [
      const DetailHeader(title: 'Mi práctica'),
      Cover(
        image: item.art,
        height: (height * .39).clamp(150.0, 350.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              completed ? 'SESIÓN COMPLETADA' : 'SESIÓN FINALIZADA',
              style: const TextStyle(
                color: M3.accent,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              item.title,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
      Text(
        item.breathing
            ? 'Vuelve a tu ritmo natural. Tómate un momento para notar cómo te sientes.'
            : 'Abre los ojos a tu ritmo. ¿Qué notas ahora?',
        style: const TextStyle(fontSize: 18, color: M3.body),
      ),
      if (completed)
        Panel(
          children: [
            ListRow(
              icon: 'check_circle',
              title:
                  '$minutes minutos de ${item.breathing ? 'respiración' : 'meditación'}',
              subtitle: 'Tu práctica quedó registrada',
            ),
          ],
        ),
      PrimaryAction(
        label: 'Volver al inicio',
        onPressed: () =>
            Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false),
      ),
      TextButton(
        onPressed: () => Navigator.pushReplacementNamed(
          context,
          item.breathing ? '/explore/breathing' : '/explore/meditations',
        ),
        child: Text(
          item.breathing ? 'Ver más ejercicios' : 'Ver más meditaciones',
        ),
      ),
    ],
  );
}

/// «Método Silva · Mi recorrido» (XHURt) y «Diez meditaciones» (qkEcU).
class SilvaJourneyScreen extends StatefulWidget {
  const SilvaJourneyScreen({
    super.key,
    required this.preferences,
    this.sessions = false,
  });
  final Preferences preferences;
  final bool sessions;
  @override
  State<SilvaJourneyScreen> createState() => _SilvaJourneyScreenState();
}

class _SilvaJourneyScreenState extends State<SilvaJourneyScreen> {
  int? first;
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.preferences,
      builder: (context, _) {
        final completed = widget.preferences.silvaCompleted;
        final done = completed.length;
        final height = MediaQuery.sizeOf(context).height;
        final largeText = MediaQuery.textScalerOf(context).scale(16) > 21;
        final perPage = height >= 760 && !largeText ? 5 : 3;
        final total = (silvaSessions.length / perPage).ceil();
        final next = silvaSessions.indexWhere(
          (session) => !completed.contains(session.day),
        );
        final page = ((first ?? next) ~/ perPage).clamp(0, total - 1);
        return Celestial(
          tint: const Color(0xFF3B6260),
          child: ScreenScroll(
            gap: 14,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              DetailHeader(
                title: widget.sessions ? 'MÉTODO SILVA' : 'PROGRAMA GUIADO',
              ),
              const Text(
                'DIEZ MEDITACIONES',
                style: TextStyle(
                  color: M3.accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const Text(
                'Diez meditaciones',
                style: TextStyle(
                  color: M3.ink,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  height: 1.05,
                ),
              ),
              Text(
                '$done de 10 completadas',
                style: const TextStyle(
                  color: M3.mint,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  minHeight: 7,
                  value: done / 10,
                  backgroundColor: M3.border,
                  valueColor: const AlwaysStoppedAnimation(M3.accent),
                ),
              ),
              for (final s in silvaSessions.skip(page * perPage).take(perPage))
                Semantics(
                  button: true,
                  label: 'Sesión ${s.day}, ${s.title}, ${s.minutes} minutos',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/silva/player',
                      arguments: s.day - 1,
                    ),
                    child: Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: M3.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: M3.border),
                      ),
                      child: Row(
                        children: [
                          IconBadge(
                            icon: completed.contains(s.day)
                                ? 'check_circle'
                                : 'play_circle',
                            color: completed.contains(s.day)
                                ? M3.accent
                                : M3.muted,
                            size: 34,
                            radius: 11,
                            iconSize: 18,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '${s.day.toString().padLeft(2, '0')} · ${s.title}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: M3.ink,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${s.minutes} min',
                            style: const TextStyle(
                              color: M3.muted,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              PageStepper(
                page: page,
                total: total,
                onChanged: (value) => setState(() => first = value * perPage),
              ),
            ],
          ),
        );
      },
    );
  }
}
