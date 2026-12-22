import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';
import 'immersive.dart' show GuidedSession;

const _moods = <(String, String, String)>[
  ('Calma', 'spa', 'En calma'),
  ('Enfoque', 'center_focus_strong', 'Con foco'),
  ('Descanso', 'bedtime', 'En descanso'),
  ('Energía', 'bolt', 'Con energía'),
];

const _screenImages = [
  'entry_checkin_1',
  'entry_checkin_2',
  'entry_checkin_3',
  'entry_checkin_4',
  'entry_checkin_5',
  'entry_checkin_6',
];

/// Pasos del recorrido opcional «Meditación diaria» (mandala3.pen · Flujo 04).
class DailyMeditationScreen extends StatefulWidget {
  const DailyMeditationScreen({
    super.key,
    required this.preferences,
    this.step = 0,
    this.firstRun = false,
  });
  final Preferences preferences;
  final int step;
  final bool firstRun;

  @override
  State<DailyMeditationScreen> createState() => _DailyMeditationScreenState();
}

class _DailyMeditationScreenState extends State<DailyMeditationScreen> {
  late int step = widget.step.clamp(0, 5);
  late String mood = widget.preferences.checkinMood;
  late String energy = widget.preferences.checkinEnergy;
  late Set<String> patterns = {...widget.preferences.checkinPatterns};
  late String support = widget.preferences.checkinSupport;
  late int minutes = widget.preferences.checkinMinutes;
  late String moment = widget.preferences.checkinMoment;
  bool saving = false;
  int planPage = 0;

  void back() {
    if (step > 0) {
      go(step - 1);
    } else {
      Navigator.maybePop(context);
    }
  }

  Future<void> go(int next) async {
    if (widget.firstRun && !widget.preferences.onboardingDone) {
      await savePartial({'first_run_checkin_step': next});
    }
    if (mounted) setState(() => step = next);
  }

  Future<void> savePartial(Map<String, dynamic> values) async {
    try {
      await widget.preferences.saveCheckin(values);
    } catch (_) {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> togglePattern(String value) async {
    if (patterns.contains(value)) {
      setState(() => patterns.remove(value));
    } else if (patterns.length < 2) {
      setState(() => patterns.add(value));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Puedes elegir hasta dos patrones.')),
        );
      }
      return;
    }
    await savePartial({'checkin_patterns': patterns.toList()});
  }

  Future<void> createWeek() async {
    setState(() => saving = true);
    try {
      await widget.preferences.saveCheckin({
        'checkin_mood': mood,
        'checkin_energy': energy,
        'checkin_patterns': patterns.toList(),
        'checkin_support': support,
        'checkin_minutes': minutes,
        'checkin_moment': moment,
        'checkin_done': true,
        if (widget.firstRun && !widget.preferences.onboardingDone)
          'first_run_checkin_step': 5,
      });
      if (mounted) {
        setState(() {
          saving = false;
          step = 5;
        });
      }
    } catch (_) {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> startToday() async {
    if (saving) return;
    setState(() => saving = true);
    final preferences = widget.preferences;
    try {
      await preferences.saveJourney({
        'minutes': minutes,
        'energy': energy,
        if (preferences.journey['first_practice_start'] == null)
          'first_practice_start': DateUtils.dateOnly(DateTime.now())
              .toIso8601String(),
      });
      if (widget.firstRun) await preferences.finishOnboarding();
      if (!mounted) return;
      setState(() => saving = false);
      if (widget.firstRun) {
        final navigator = Navigator.of(context);
        navigator.pushNamedAndRemoveUntil('/first-practice', (_) => false);
        navigator.pushNamed('/first-practice/session');
      } else {
        Navigator.pushNamed(context, '/first-practice/session');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo abrir tu práctica. Inténtalo de nuevo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final week = checkinWeekFor(support, minutes);
    final (eyebrow, title, copy) = switch (step) {
      0 => (
        'ESTADO DE HOY',
        '¿Cómo llegas hoy?',
        'Elige el estado que más se parece a cómo te sientes.',
      ),
      1 => (
        'ÚLTIMOS 7 DÍAS',
        '¿Cómo estuvo tu energía esta semana?',
        'Piensa en cómo te sentiste la mayoría de los días.',
      ),
      2 => (
        'LO QUE TE INTERRUMPE',
        '¿Qué te dificulta hacer una pausa?',
        'Elige hasta dos opciones.',
      ),
      3 => (
        'TU PRIORIDAD',
        '¿Qué te ayudaría esta semana?',
        'Tu elección orientará las prácticas de tu plan.',
      ),
      4 => (
        'TU RUTINA',
        '¿Cuánto tiempo quieres dedicarle?',
        'Elige una duración aproximada y un momento del día.',
      ),
      _ => (
        'TU PLAN DE PRÁCTICAS',
        widget.firstRun
            ? 'Tu primera semana está lista'
            : 'Tu semana está lista',
        'Tienes una práctica para cada día. Empieza cuando tengas un momento.',
      ),
    };
    final viewHeight = MediaQuery.sizeOf(context).height;
    final top = (viewHeight * .045 - MediaQuery.paddingOf(context).top).clamp(
      8.0,
      32.0,
    );

    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && step > 0) back();
      },
      child: Scaffold(
        backgroundColor: M3.bg,
        body: AppFrame(
          image: 'assets/m3/${_screenImages[step]}.jpg',
          alignment: Alignment.topCenter,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xB90B141B),
              Color(0xBB0D1822),
              Color(0xE3101819),
              Color(0xFF101819),
            ],
            stops: [0, 0.28, 0.52, 1],
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, top, 20, 0),
                      child: OnboardingStepper(step: step + 1, onBack: back),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        key: PageStorageKey(step),
                        padding: EdgeInsets.fromLTRB(
                          20,
                          viewHeight >= 1000 ? 18 : 10,
                          20,
                          8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              eyebrow,
                              style: const TextStyle(
                                color: Color(0xFFF5D08A),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              title,
                              style: const TextStyle(
                                color: M3.ink,
                                fontSize: 29,
                                fontWeight: FontWeight.w800,
                                height: 1.12,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              copy,
                              style: const TextStyle(
                                color: Color(0xFFEDF4FF),
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                height: 1.45,
                              ),
                            ),
                            SizedBox(height: viewHeight >= 1000 ? 18 : 10),
                            ..._body(week, viewHeight),
                            if (widget.firstRun && step == 5)
                              TextButton(
                                onPressed: () =>
                                    Navigator.pushNamed(context, '/login'),
                                child: const Text('Ya tengo una cuenta'),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                      child: Column(
                        children: [
                          _cta(),
                          if (step == 0 || step == 5) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'Puedes cambiar tus respuestas después.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: M3.body, fontSize: 13),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cta() {
    final String label;
    final String icon;
    final VoidCallback? onTap;
    switch (step) {
      case 0:
        label = 'Empezar';
        icon = 'arrow_forward';
        onTap = () => go(1);
      case 1 || 2 || 3:
        label = 'Continuar';
        icon = 'arrow_forward';
        onTap = () => go(step + 1);
      case 4:
        label = 'Crear mi semana';
        icon = 'event_available';
        onTap = saving ? null : createWeek;
      default:
        label = 'Empezar la práctica de hoy';
        icon = 'play_arrow';
        onTap = saving ? null : startToday;
    }
    return PrimaryAction(label: label, icon: icon, onPressed: onTap);
  }

  List<Widget> _body(List<CheckinDay> week, double viewHeight) {
    final perPage = viewHeight >= 900 ? 5 : 4;
    final pages = (week.length / perPage).ceil();
    final page = planPage.clamp(0, pages - 1);
    final start = page * perPage;
    final end = math.min(start + perPage, week.length);
    final today = DateUtils.dateOnly(DateTime.now());
    final weekdays = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
    final startDay = widget.preferences.practiceDayIndex;
    final orderedDays = [
      for (var i = 0; i < week.length; i++) week[(startDay + i) % week.length],
    ];
    return switch (step) {
      0 => [
        _MoodOrbit(
          selected: mood,
          onSelect: (value) async {
            setState(() => mood = value);
            await savePartial({'checkin_mood': value});
          },
        ),
        const SizedBox(height: 10),
        const _TrustCard(),
      ],
      1 => [
        for (final (name, detail) in checkinEnergies)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: _ImageOption(
              image: _energyImage(name),
              title: name,
              detail: detail,
              selected: energy == name,
              height: 62,
              onTap: () async {
                setState(() => energy = name);
                await savePartial({'checkin_energy': name});
              },
            ),
          ),
      ],
      2 => [
        _optionGrid([
          for (final name in checkinPatterns)
            _PatternTile(
              title: name,
              image: _patternImage(name),
              selected: patterns.contains(name),
              onTap: () => togglePattern(name),
            ),
        ]),
      ],
      3 => [
        for (final (title, detail) in checkinSupports)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ImageOption(
              image: _supportImage(title),
              title: title,
              detail: detail,
              selected: support == title,
              height: 78,
              onTap: () async {
                setState(() => support = title);
                await savePartial({'checkin_support': title});
              },
            ),
          ),
      ],
      4 => [
        _optionGrid([
          for (final (value, label) in checkinDurations)
            _DurationCard(
              minutes: value,
              label: label,
              image: _durationImage(value),
              selected: minutes == value,
              onTap: () async {
                setState(() => minutes = value);
                await savePartial({'checkin_minutes': value});
              },
            ),
        ], columns: 3),
        const SizedBox(height: 18),
        const Text(
          '¿CUÁNDO TE VIENE BIEN?',
          style: TextStyle(
            color: M3.ink,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 8),
        _optionGrid([for (final item in checkinMoments) _momentTile(item)]),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: M3.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: M3.border),
          ),
          child: Row(
            children: [
              const IconBadge(
                icon: 'notifications_active',
                size: 42,
                radius: 13,
                iconSize: 21,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tu momento de práctica',
                      style: TextStyle(
                        color: M3.ink,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$moment. Puedes cambiarlo después.',
                      style: const TextStyle(
                        color: M3.body,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
      _ => [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            image: const DecorationImage(
              image: AssetImage('assets/m3/entry_plan_summary.jpg'),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Color(0xA2101819),
                BlendMode.srcOver,
              ),
            ),
            color: M3.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: M3.border),
          ),
          child: Row(
            children: [
              const IconBadge(
                icon: 'center_focus_strong',
                color: Color(0xFFFFE3AE),
                background: Color(0xE6121B22),
                border: Color(0x80F7ECD4),
                size: 44,
                radius: 13,
                iconSize: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PRIORIDAD · ${support.toUpperCase()}',
                      style: const TextStyle(
                        color: M3.body,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Energía ${energy.toLowerCase()} · $minutes min · ${moment.toLowerCase()}',
                      style: const TextStyle(
                        color: M3.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (var i = start; i < end; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: i == 0
                  ? (saving ? null : startToday)
                  : () => Navigator.pushNamed(
                      context,
                      '/immersive/prepare',
                      arguments: GuidedSession(
                        orderedDays[i].title,
                        support,
                        orderedDays[i].minutes,
                        'entry_plan_summary',
                      ),
                    ),
              child: Container(
                constraints: const BoxConstraints(minHeight: 46),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: M3.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: i == 0 ? M3.accent : M3.border,
                    width: i == 0 ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == 0 ? M3.accent : M3.accentSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        i == 0
                            ? 'HOY'
                            : weekdays[DateTime(
                                    today.year,
                                    today.month,
                                    today.day + i,
                                  ).weekday -
                                  1],
                        style: TextStyle(
                          color: i == 0 ? M3.onAccent : M3.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        orderedDays[i].title,
                        style: const TextStyle(
                          color: M3.ink,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${orderedDays[i].minutes} min',
                      style: const TextStyle(
                        color: M3.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Glyph(
                      orderedDays[i].icon,
                      color: i == 0 ? M3.accent : const Color(0xFFF8F7F3),
                      size: 19,
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (pages > 1)
          PageStepper(
            page: page,
            total: pages,
            onChanged: (value) => setState(() => planPage = value),
          ),
      ],
    };
  }

  Widget _optionGrid(List<Widget> options, {int columns = 2}) => LayoutBuilder(
    builder: (context, box) {
      final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
      final count = largeText ? 1 : columns;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final option in options)
            SizedBox(
              width: (box.maxWidth - (count - 1) * 8) / count,
              child: option,
            ),
        ],
      );
    },
  );

  Widget _momentTile((String, String) item) {
    final (label, icon) = item;
    final selected = moment == label;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          setState(() => moment = label);
          await savePartial({'checkin_moment': label});
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 66),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: M3.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? M3.accent : M3.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              IconBadge(icon: icon, size: 36, radius: 11, iconSize: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: M3.ink,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ),
              if (selected)
                const Glyph('check_circle', color: M3.accent, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustCard extends StatelessWidget {
  const _TrustCard();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: M3.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: M3.border),
    ),
    child: Row(
      children: [
        const IconBadge(
          icon: 'verified_user',
          size: 42,
          radius: 21,
          iconSize: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Privado y bajo tu control',
                style: TextStyle(
                  color: M3.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Tus respuestas se guardan en este dispositivo.',
                style: const TextStyle(
                  color: M3.body,
                  fontSize: 14,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MoodOrbit extends StatelessWidget {
  const _MoodOrbit({required this.selected, required this.onSelect});
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    Widget chip(String name, String icon) {
      final active = selected == name;
      final iconColor = switch (name) {
        'Calma' => M3.ink,
        'Enfoque' => M3.accent,
        'Descanso' => const Color(0xFFCFC3FF),
        _ => M3.gold,
      };
      return Semantics(
        button: true,
        selected: active,
        label: name,
        child: InkWell(
          borderRadius: BorderRadius.circular(19),
          onTap: () => onSelect(name),
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 0, 13, 0),
            height: 38,
            decoration: BoxDecoration(
              color: active ? M3.accent : M3.surface,
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: active ? M3.accent : M3.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: M3.surfaceElevated,
                    shape: BoxShape.circle,
                  ),
                  child: Glyph(icon, color: iconColor, size: 15),
                ),
                const SizedBox(width: 7),
                Text(
                  name,
                  style: TextStyle(
                    color: active ? M3.onAccent : M3.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final centerLabel = _moods
        .firstWhere((m) => m.$1 == selected, orElse: () => _moods.first)
        .$3;
    if (MediaQuery.sizeOf(context).height < 960 ||
        MediaQuery.sizeOf(context).width < 370 ||
        MediaQuery.textScalerOf(context).scale(14) > 20) {
      return Column(
        spacing: 12,
        children: [
          ClipOval(
            child: Image.asset(
              'assets/m3/entry_checkin_orb.jpg',
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, icon, _) in _moods) chip(label, icon),
            ],
          ),
        ],
      );
    }
    const size = 380.0;
    return Center(
      child: SizedBox(
        width: size,
        height: 392,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = math.min(1.0, constraints.maxWidth / size);
            return Transform.scale(
              scale: scale,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 340,
                    height: 340,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Color(0x330E3182), Color(0x002550D6)],
                      ),
                    ),
                  ),
                  Container(
                    width: 290,
                    height: 290,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0x293E63E8),
                        width: 1.5,
                      ),
                    ),
                  ),
                  Container(
                    width: 234,
                    height: 234,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xB3FFFFFF),
                        width: 8,
                      ),
                    ),
                  ),
                  Container(
                    width: 210,
                    height: 210,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      image: const DecorationImage(
                        image: AssetImage('assets/m3/entry_checkin_orb.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  CustomPaint(
                    size: const Size.square(294),
                    painter: _SelectedMoodArc(
                      _moods.indexWhere((m) => m.$1 == selected),
                    ),
                  ),
                  for (final pos in const [
                    Offset(0, -140),
                    Offset(145, 0),
                    Offset(0, 140),
                    Offset(-145, 0),
                  ])
                    Transform.translate(
                      offset: pos,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFC6D2EA),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    left: 0,
                    right: 0,
                    child: Center(child: chip('Calma', _moods[0].$2)),
                  ),
                  Positioned(
                    top: 176,
                    right: 2,
                    child: chip('Enfoque', _moods[1].$2),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 0,
                    right: 0,
                    child: Center(child: chip('Descanso', _moods[2].$2)),
                  ),
                  Positioned(
                    top: 176,
                    left: 2,
                    child: chip('Energía', _moods[3].$2),
                  ),
                  IgnorePointer(
                    child: Transform.translate(
                      offset: const Offset(0, 62),
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 118,
                          minHeight: 52,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xEB152122),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: M3.border),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Hoy llegas',
                              style: TextStyle(
                                color: M3.body,
                                fontSize: 12,
                                height: 1.2,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              centerLabel,
                              style: const TextStyle(
                                color: M3.ink,
                                fontSize: 14,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SelectedMoodArc extends CustomPainter {
  const _SelectedMoodArc(this.selected);
  final int selected;

  @override
  void paint(Canvas canvas, Size size) {
    final arc = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width - 4,
      height: size.height - 4,
    );
    canvas.drawArc(
      arc,
      (selected - 1) * math.pi / 2 - .5,
      1,
      false,
      Paint()
        ..color = M3.accent
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_SelectedMoodArc oldDelegate) =>
      selected != oldDelegate.selected;
}

class _ImageOption extends StatelessWidget {
  const _ImageOption({
    required this.image,
    required this.title,
    required this.detail,
    required this.selected,
    required this.height,
    required this.onTap,
  });
  final String image;
  final String title;
  final String detail;
  final bool selected;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: title,
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: height),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? M3.accent : M3.border,
            width: selected ? 2.5 : 1,
          ),
          image: DecorationImage(
            image: AssetImage('assets/m3/$image.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xF5091516), Color(0xC2091516)],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: M3.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      detail,
                      style: const TextStyle(
                        color: M3.body,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SelectionDot(selected: selected),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PatternTile extends StatelessWidget {
  const _PatternTile({
    required this.title,
    required this.image,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String image;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: title,
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 118),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? M3.accent : M3.border,
            width: selected ? 2.5 : 1,
          ),
          image: DecorationImage(
            image: AssetImage('assets/m3/$image.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x32091516), Color(0xC2091516), Color(0xF2091516)],
              stops: [0, .5, 1],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: SelectionDot(selected: selected),
              ),
              const SizedBox(height: 25),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: const TextStyle(
                    color: M3.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DurationCard extends StatelessWidget {
  const _DurationCard({
    required this.minutes,
    required this.label,
    required this.image,
    required this.selected,
    required this.onTap,
  });
  final int minutes;
  final String label;
  final String image;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: '$minutes minutos, $label',
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 112),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? M3.accent : M3.border,
            width: selected ? 2.5 : 1,
          ),
          image: DecorationImage(
            image: AssetImage('assets/m3/$image.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x32091516), Color(0xC2091516), Color(0xF2091516)],
              stops: [0, .5, 1],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: SelectionDot(selected: selected),
              ),
              const SizedBox(height: 14),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$minutes',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const TextSpan(
                      text: ' min',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                style: const TextStyle(color: M3.ink),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: M3.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

String _energyImage(String name) => switch (name) {
  'Muy baja' => 'entry_energy_1',
  'Baja' => 'entry_energy_2',
  'Variable' => 'entry_energy_3',
  'Estable' => 'entry_energy_4',
  _ => 'entry_energy_5',
};

String _patternImage(String name) => switch (name) {
  'Pensamientos acelerados' => 'entry_pattern_1',
  'Tensión corporal' => 'entry_pattern_2',
  'Dificultad de foco' => 'entry_pattern_3',
  'Me desconecto' => 'entry_pattern_4',
  'Dejo el descanso' => 'entry_pattern_5',
  _ => 'entry_pattern_6',
};

String _supportImage(String name) => switch (name) {
  'Bajar el ruido' => 'entry_support_1',
  'Recuperar el enfoque' => 'entry_support_2',
  'Preparar el descanso' => 'entry_support_3',
  _ => 'entry_support_4',
};

String _durationImage(int minutes) => switch (minutes) {
  3 => 'entry_duration_3',
  8 => 'entry_duration_8',
  _ => 'entry_duration_15',
};
