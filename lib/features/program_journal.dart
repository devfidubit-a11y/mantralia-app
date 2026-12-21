import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';

/// «Deja de ser tú · Registro de práctica» (mandala3.pen).
class ProgramDiaryScreen extends StatefulWidget {
  const ProgramDiaryScreen({
    super.key,
    required this.preferences,
    this.dayIndex,
    this.finished = false,
  });
  final Preferences preferences;
  final int? dayIndex;
  final bool finished;

  @override
  State<ProgramDiaryScreen> createState() => _ProgramDiaryScreenState();
}

class _ProgramDiaryScreenState extends State<ProgramDiaryScreen> {
  late final int absoluteDay =
      (widget.dayIndex ?? (widget.preferences.journeyCount('deja') - 1)).clamp(
        0,
        27,
      );
  late final int weekIndex = absoluteDay ~/ 7;
  late final int day = absoluteDay % 7;
  late final week = dispensaWeeks[weekIndex];
  late final TextEditingController controller = TextEditingController(
    text: widget.preferences.diaryNote(absoluteDay) ?? '',
  );
  bool saving = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> close({required bool saveNote}) async {
    if (saving) return;
    setState(() => saving = true);
    final preferences = widget.preferences;
    final wasComplete = preferences.journeyCount('deja') >= 28;
    try {
      await preferences.saveDiaryNote(
        absoluteDay,
        saveNote ? controller.text : null,
        finishPractice: widget.finished,
      );
      if (!mounted) return;
      if (!wasComplete && preferences.journeyCount('deja') == 28) {
        Navigator.pushReplacementNamed(context, '/program/deja/completed');
      } else {
        Navigator.pop(context, true);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se guardó el diario. Inténtalo de nuevo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = widget.preferences.journeyCount('deja').clamp(0, 28);
    final nextIndex = widget.finished && absoluteDay == completed
        ? completed + 1
        : completed;
    final nextDay = nextIndex < 28
        ? dispensaWeeks[nextIndex ~/ 7].days[nextIndex % 7]
        : null;
    final session = week.days[day];
    final complete = completed == 28;
    final leaveLabel = widget.finished
        ? 'Continuar sin guardar la nota'
        : 'Salir sin guardar';
    return Celestial(
      tint: const Color(0xFF684D47),
      child: ScreenScroll(
        gap: 16,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            children: [
              RoundAction(
                icon: 'arrow_back',
                label: 'Volver',
                size: 40,
                radius: 14,
                fill: M3.surface,
                border: M3.border,
                iconSize: 20,
                onTap: () => Navigator.maybePop(context),
              ),
              const Expanded(
                child: Text(
                  'MI DIARIO',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: M3.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 40),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 210,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/m3/program_week.jpg', fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00101013), Color(0xD9101013)],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SEMANA ${week.number}  ·  DÍA ${day + 1}  ·  ${session.minutes} MIN',
                          style: const TextStyle(
                            color: M3.accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          session.title,
                          style: const TextStyle(
                            color: M3.ink,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Text(
            '¿Qué notaste al hacer una pausa?',
            style: TextStyle(
              color: M3.ink,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              height: 1.15,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF242428),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: M3.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  minLines: 3,
                  maxLines: 6,
                  style: const TextStyle(
                    color: M3.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Escribe lo que notaste…',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Nota opcional',
                        style: TextStyle(
                          color: Color(0xFFD1CED4),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Glyph('edit', color: M3.accent, size: 22),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$completed de 28 prácticas',
                style: const TextStyle(
                  color: M3.accent,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  minHeight: 6,
                  value: completed / 28,
                  backgroundColor: const Color(0xFF424247),
                  valueColor: const AlwaysStoppedAnimation(M3.accent),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                complete
                    ? 'Completaste las cuatro semanas. Elige una práctica para mantener en tu rutina.'
                    : widget.finished
                    ? nextDay == null
                          ? 'Confirma el cierre para terminar el programa.'
                          : 'Sigue: ${nextDay.title} · ${nextDay.minutes} min'
                    : 'Tu nota se guarda en este dispositivo.',
                style: const TextStyle(
                  color: Color(0xFFD1CED4),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ],
          ),
          PrimaryAction(
            label: widget.finished
                ? 'Guardar y volver al programa'
                : 'Guardar y salir',
            onPressed: saving ? null : () => close(saveNote: true),
          ),
          Semantics(
            button: true,
            label: leaveLabel,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: saving ? null : () => close(saveNote: false),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  leaveLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: M3.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// «Deja de ser tú · Programa completado» (mandala3.pen).
class ProgramCompletedScreen extends StatelessWidget {
  const ProgramCompletedScreen({super.key, required this.preferences});
  final Preferences preferences;

  @override
  Widget build(BuildContext context) {
    final done = preferences.journeyCount('deja').clamp(0, 28);
    final completed = done == 28;
    return Celestial(
      tint: const Color(0xFF3C536C),
      child: Column(
        children: [
          Expanded(
            child: ScreenScroll(
              gap: 14,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                Row(
                  children: [
                    RoundAction(
                      icon: 'arrow_back',
                      label: 'Volver',
                      size: 40,
                      radius: 14,
                      fill: M3.surface,
                      border: M3.border,
                      iconSize: 20,
                      onTap: () => Navigator.maybePop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'MI RECORRIDO',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: M3.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
                const Cover(
                  image: 'program_silva_intro',
                  height: 220,
                  radius: 24,
                  padding: EdgeInsets.zero,
                  child: SizedBox.expand(),
                ),
                Text(
                  completed ? 'PROGRAMA COMPLETADO' : 'PROGRAMA EN CURSO',
                  style: const TextStyle(
                    color: M3.accent,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                const Text(
                  'Deja de ser tú',
                  style: TextStyle(
                    color: M3.ink,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    letterSpacing: -0.6,
                  ),
                ),
                Text(
                  completed
                      ? 'Completaste las cuatro semanas. Elige una práctica para mantener en tu rutina.'
                      : 'Puedes retomar el programa y seguir registrando tus prácticas.',
                  style: const TextStyle(
                    color: Color(0xFFD1CED4),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF242428),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: M3.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Glyph(
                            'check_circle',
                            color: M3.accent,
                            size: 28,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '$done de 28 prácticas',
                              style: const TextStyle(
                                color: M3.ink,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          minHeight: 7,
                          value: done / 28,
                          backgroundColor: const Color(0xFF424247),
                          valueColor: const AlwaysStoppedAnimation(M3.accent),
                        ),
                      ),
                    ],
                  ),
                ),
                PrimaryAction(
                  label: 'Elegir una práctica',
                  icon: 'arrow_forward',
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, '/program/deja'),
                ),
                Semantics(
                  button: true,
                  label: 'Explorar otros programas',
                  child: InkWell(
                    onTap: () =>
                        Navigator.pushReplacementNamed(context, '/programs'),
                    borderRadius: BorderRadius.circular(12),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Explorar otros programas',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: M3.ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
