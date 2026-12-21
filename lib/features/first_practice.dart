import 'dart:async';

import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';
import 'immersive.dart' show shelfMeditations;
import 'shell.dart';

enum PracticeHomeState { first, saved, paused, next }

String _dayKey(DateTime date) =>
    DateUtils.dateOnly(date).toIso8601String().split('T').first;

int _savedSeconds(Preferences p) =>
    p.journey['first_practice_paused_on'] == _dayKey(DateTime.now())
    ? p.journeyCount('first_practice_seconds')
    : 0;

class FirstPracticeHome extends StatelessWidget {
  const FirstPracticeHome(
    this.preferences, {
    super.key,
    this.preview,
    this.embedded = false,
  });
  final Preferences preferences;
  final PracticeHomeState? preview;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final p = preferences;
    final week = checkinWeekFor(p.checkinSupport, p.checkinMinutes);
    final saved = p.journey['first_practice_day'] as String?;
    final elapsed = _savedSeconds(p);
    final today = _dayKey(DateTime.now());
    final state =
        preview ??
        (saved == today
            ? PracticeHomeState.saved
            : elapsed > 0
            ? PracticeHomeState.paused
            : saved != null
            ? PracticeHomeState.next
            : PracticeHomeState.first);
    final (subtitle, badge, art, action) = switch (state) {
      PracticeHomeState.first => (
        preview == null
            ? 'Tu plan está listo'
            : 'Vista previa · Premium activo',
        'PRIMERA PRÁCTICA',
        'entry_practice_first',
        'Empezar',
      ),
      PracticeHomeState.saved => (
        'Hoy completaste tu práctica',
        'MAÑANA',
        'entry_practice_saved',
        'Ver plan',
      ),
      PracticeHomeState.paused => (
        'Tu práctica quedó en pausa',
        'EN PAUSA',
        'entry_practice_paused',
        'Retomar',
      ),
      PracticeHomeState.next => (
        '¿Te apetece una pausa?',
        'PRÁCTICA DE HOY',
        'entry_practice_next',
        'Empezar',
      ),
    };
    final index = preview == null
        ? (p.practiceDayIndex + (state == PracticeHomeState.saved ? 1 : 0)) %
              week.length
        : (state == PracticeHomeState.saved || state == PracticeHomeState.next
              ? 1
              : 0);
    final card = week[index];
    final name = p.displayName.trim().split(RegExp(r'\s+')).first;
    final content = ScreenScroll(
      gap: 14,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      children: [
        PageHeader(title: 'Hola, $name', subtitle: subtitle),
        Cover(
          image: art,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 6,
                children: [
                  GlassPill(icon: 'spa', label: badge),
                  GlassPill(icon: 'schedule', label: '${card.minutes} MIN'),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                card.title,
                style: const TextStyle(
                  color: M3.ink,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      state == PracticeHomeState.paused && elapsed > 0
                          ? '${elapsed ~/ 60} min de ${card.minutes}'
                          : p.checkinSupport,
                    ),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      state == PracticeHomeState.saved
                          ? '/checkin/plan'
                          : '/first-practice/session',
                    ),
                    child: Text(action),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SectionTitle('Una pausa breve'),
        Panel(
          children: [
            ListRow(
              icon: 'spa',
              title: 'Aquí y ahora',
              subtitle: 'Meditación de atención plena',
              onTap: () => Navigator.pushNamed(
                context,
                '/immersive/prepare',
                arguments: shelfMeditations.first,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (label, value) in [
              ('ESTA SEMANA', '${p.journeyCount('weekDays')} días'),
              ('PRÁCTICA', '${p.journeyCount('practice_minutes')} min'),
              ('META', '3 días'),
            ])
              Expanded(
                child: Column(
                  spacing: 5,
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: M3.body,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .35,
                      ),
                    ),
                    Text(
                      value,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        OutlinedButton.icon(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => const AlertDialog(
              title: Text('Métodos de práctica'),
              scrollable: true,
              content: _PracticeMethods(),
            ),
          ),
          icon: const Icon(Icons.explore_outlined),
          label: const Text('Métodos de práctica · 6 rutas'),
        ),
      ],
    );
    if (embedded) return content;
    return Celestial(
      tint: const Color(0xFF1C3A3C),
      child: Column(
        children: [
          Expanded(child: content),
          TabBarM3(
            index: 0,
            onSelect: (index) {
              if (index > 0) {
                Navigator.pushReplacementNamed(
                  context,
                  const ['/home', '/practices', '/signals', '/profile'][index],
                );
              }
            },
            onQuick: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => QuickSheet(preferences: p),
            ),
          ),
        ],
      ),
    );
  }
}

class _PracticeMethods extends StatelessWidget {
  const _PracticeMethods();

  static const entries = [
    ('Método Silva', '10 prácticas', 'psychology', '/silva'),
    ('Visualización Silva', 'Ensayo mental', 'visibility', '/silva/visual'),
    ('Horas espejo', 'Rituales', 'schedule', '/mirror'),
    ('Frecuencias', 'Sonidos', 'waves', '/frequencies'),
    ('Chakras', '7 centros', 'spa', '/chakras'),
    ('Ciclo lunar', '4 fases', 'bedtime', '/lunar'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (title, detail, icon, route) in entries)
        ListRow(
          icon: icon,
          title: title,
          subtitle: detail,
          onTap: () {
            final navigator = Navigator.of(context);
            navigator.pop();
            navigator.pushNamed(route);
          },
        ),
    ],
  );
}

/// Pausa con temporizador. El avance se guarda al salir o al terminar.
class FirstPracticeSession extends StatefulWidget {
  const FirstPracticeSession(this.preferences, {super.key});
  final Preferences preferences;

  @override
  State<FirstPracticeSession> createState() => _FirstPracticeSessionState();
}

class _FirstPracticeSessionState extends State<FirstPracticeSession> {
  Preferences get p => widget.preferences;
  late final week = checkinWeekFor(p.checkinSupport, p.checkinMinutes);
  late final offset = p.practiceDayIndex;
  late final today = week[offset];
  late final total = today.minutes * 60;
  late int elapsed = _savedSeconds(p).clamp(0, total);
  Timer? timer;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    start();
  }

  void start() {
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (++elapsed >= total) {
        elapsed = total;
        unawaited(leave(completed: true));
      } else {
        setState(() {});
      }
    });
  }

  Future<void> leave({required bool completed}) async {
    if (busy) return;
    timer?.cancel();
    setState(() => busy = true);
    try {
      final today = _dayKey(DateTime.now());
      final recorded = p.journey['first_practice_day'] == today;
      await p.saveJourney({
        'first_practice_seconds': completed ? 0 : elapsed,
        'first_practice_paused_on': today,
        if (completed) ...{
          'first_practice_day': today,
          if (!recorded) ...{
            'practices': p.journeyCount('practices') + 1,
            'weekDays': (p.journeyCount('weekDays') + 1).clamp(0, 7),
            'practice_minutes':
                p.journeyCount('practice_minutes') + this.today.minutes,
          },
        },
      });
      if (mounted) {
        if (completed) {
          Navigator.pushReplacementNamed(context, '/first-practice/completed');
        } else {
          final navigator = Navigator.of(context);
          if (navigator.canPop()) {
            navigator.pop();
          } else {
            navigator.pushReplacementNamed('/first-practice');
          }
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No pudimos guardar tu práctica. Inténtalo de nuevo.',
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String clock(int value) =>
      '${value ~/ 60}:${(value % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) unawaited(leave(completed: false));
    },
    child: Celestial(
      child: ScreenScroll(
        gap: 12,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
        children: [
          DetailHeader(
            title: p.checkinSupport,
            onBack: () => leave(completed: false),
            actionIcon: 'close',
            actionLabel: 'Salir de la práctica',
            onAction: () => leave(completed: false),
          ),
          Center(
            child: SizedBox.square(
              dimension: (MediaQuery.sizeOf(context).height * .235).clamp(
                112.0,
                226.0,
              ),
              child: Cover(
                image: 'entry_practice_today',
                padding: EdgeInsets.zero,
              ),
            ),
          ),
          PageHeader(
            title: today.title,
            subtitle: 'Práctica en silencio · ${today.minutes} min',
          ),
          LinearProgressIndicator(
            value: elapsed / total,
            color: M3.accent,
            backgroundColor: M3.surface,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(clock(elapsed)), Text(clock(total))],
          ),
          Center(
            child: IconButton.filled(
              tooltip: timer?.isActive == true
                  ? 'Pausar práctica'
                  : 'Retomar práctica',
              onPressed: busy
                  ? null
                  : () => setState(() {
                      if (timer?.isActive == true) {
                        timer?.cancel();
                      } else {
                        start();
                      }
                    }),
              iconSize: 32,
              icon: Icon(
                timer?.isActive == true ? Icons.pause : Icons.play_arrow,
              ),
            ),
          ),
          if (offset + 1 < week.length)
            OutlinedButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Para después'),
                  scrollable: true,
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final day in week.skip(offset + 1).take(3))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(day.title),
                          subtitle: Text('${day.label} · ${day.minutes} min'),
                        ),
                    ],
                  ),
                ),
              ),
              icon: const Icon(Icons.queue_music),
              label: const Text('Para después'),
            ),
          TextButton(
            onPressed: busy ? null : () => leave(completed: false),
            child: const Text('Guardar avance y salir'),
          ),
        ],
      ),
    ),
  );
}

class FirstPracticeCompleted extends StatelessWidget {
  const FirstPracticeCompleted(this.preferences, {super.key});
  final Preferences preferences;

  @override
  Widget build(BuildContext context) {
    final p = preferences;
    final tomorrow = checkinWeekFor(
      p.checkinSupport,
      p.checkinMinutes,
    )[(p.practiceDayIndex + 1) % 7];
    final days = p.journeyCount('weekDays');
    return Celestial(
      child: ScreenScroll(
        gap: 12,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
        children: [
          DetailHeader(
            title: 'MI PRÁCTICA',
            onBack: () => Navigator.maybePop(context),
            actionIcon: 'event',
            actionLabel: 'Programar recordatorio',
            onAction: () => Navigator.pushNamed(context, '/alarm/new'),
          ),
          Cover(
            image: 'entry_practice_completed',
            height: (MediaQuery.sizeOf(context).height * .30).clamp(
              120.0,
              340.0,
            ),
          ),
          PageHeader(
            eyebrow: p.checkinSupport.toUpperCase(),
            title: 'Práctica completada',
            subtitle: 'Mañana · ${tomorrow.title} · ${tomorrow.minutes} min',
          ),
          Panel(
            padding: const EdgeInsets.all(16),
            children: [
              Text('$days de 3 días esta semana'),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: (days / 3).clamp(0.0, 1.0),
                color: M3.accent,
              ),
            ],
          ),
          Panel(
            children: [
              ListRow(
                icon: 'notifications',
                title: 'Recordarme mañana',
                subtitle: 'Elige una hora',
                onTap: () => Navigator.pushNamed(context, '/alarm/new'),
              ),
            ],
          ),
          PrimaryAction(
            label: 'Volver al inicio',
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/first-practice',
              (_) => false,
            ),
          ),
        ],
      ),
    );
  }
}
