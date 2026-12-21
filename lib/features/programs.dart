import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';

class Program4WeekScreen extends StatelessWidget {
  const Program4WeekScreen({super.key, required this.preferences});
  final Preferences preferences;

  @override
  Widget build(BuildContext context) {
    final done = preferences.journeyCount('deja').clamp(0, 28);
    final week = (done ~/ 7).clamp(0, 3);
    final data = dispensaWeeks[week];
    final day = done % 7;
    return Celestial(
      tint: const Color(0xFF3B6260),
      child: ScreenScroll(
        gap: 16,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          DetailHeader(title: 'PROGRAMA GUIADO', actionIcon: 'close', onAction: () => Navigator.pop(context)),
          const Text('4 SEMANAS · 28 PRÁCTICAS', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const Text(
            'Deja de ser tú',
            style: TextStyle(color: M3.ink, fontSize: 40, fontWeight: FontWeight.w600, letterSpacing: -1.1, height: 0.98),
          ),
          const Text(
            'Guía de Mantralia inspirada en el libro de Joe Dispenza. Una práctica para cada día.',
            style: TextStyle(color: M3.body, fontSize: 15, fontWeight: FontWeight.w500, height: 1.35),
          ),
          Panel(
            padding: const EdgeInsets.all(15),
            radius: 22,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tu recorrido', style: TextStyle(color: M3.ink, fontSize: 15.5, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('Semana ${week + 1} · Día ${day + 1}', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  Container(
                    height: 28,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(color: M3.accentSoft, borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Glyph('local_fire_department', color: M3.accent, size: 15),
                        const SizedBox(width: 6),
                        Text('${preferences.journeyCount('dejaStreak')} días', style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(
                  minHeight: 6,
                  value: done / 28,
                  backgroundColor: M3.border,
                  valueColor: const AlwaysStoppedAnimation(M3.accent),
                ),
              ),
              const SizedBox(height: 8),
              Text('$done de 28 prácticas completadas', style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: M3.border),
              image: const DecorationImage(image: AssetImage('assets/m3/program_week.jpg'), fit: BoxFit.cover),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [const Color(0xA6111516), const Color(0xF5090B0C)],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 26,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(color: M3.accent, borderRadius: BorderRadius.circular(13)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Glyph('play_circle', color: M3.onAccent, size: 14),
                              const SizedBox(width: 6),
                              Text('SEMANA ${data.number}', style: const TextStyle(color: M3.onAccent, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.6)),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text('${(done % 7).clamp(0, 7)} / 7 días', style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(data.title, style: const TextStyle(color: M3.ink, fontSize: 23, fontWeight: FontWeight.w700, height: 1.1)),
                    const SizedBox(height: 6),
                    Text(data.description, style: const TextStyle(color: M3.body, fontSize: 13.5, fontWeight: FontWeight.w500, height: 1.35)),
                    const SizedBox(height: 10),
                    Semantics(
                      button: true,
                      label: 'Hoy, día ${day + 1}, ${data.days[day].title}, ${data.days[day].minutes} minutos',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.pushNamed(context, '/program/deja/week', arguments: week),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 54),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: M3.bgWarm,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: M3.border),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: M3.accent, shape: BoxShape.circle, border: Border.all(color: M3.border, width: 1.5)),
                                child: const Glyph('headphones', color: M3.onAccent, size: 23),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Hoy · Día ${day + 1}', style: const TextStyle(color: M3.ink, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                                    const SizedBox(height: 2),
                                    Text(data.days[day].title, style: const TextStyle(color: M3.ink, fontSize: 14.5, fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                              Container(
                                width: 42,
                                height: 42,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: M3.bg,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFFC3DFAE)),
                                ),
                                child: const Glyph('play_arrow', color: M3.ink, size: 24),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle('Tu ruta de 4 semanas', trailing: 'Ver semanas'),
              const SizedBox(height: 10),
              Panel(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                radius: 22,
                children: [
                  for (final w in dispensaWeeks)
                    Semantics(
                      button: true,
                      label: 'Semana ${w.number}, ${w.title}',
                      child: InkWell(
                        onTap: () => Navigator.pushNamed(context, '/program/deja/week', arguments: w.number - 1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: Border(bottom: w.number == 4 ? BorderSide.none : const BorderSide(color: M3.border)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: w.number == data.number ? M3.accent : M3.surfaceElevated,
                                  border: Border.all(color: M3.border),
                                ),
                                child: Text(
                                  '${w.number}',
                                  style: TextStyle(color: w.number == data.number ? M3.onAccent : M3.ink, fontSize: 14, fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(w.title, style: const TextStyle(color: M3.ink, fontSize: 14, fontWeight: FontWeight.w700)),
                                    const SizedBox(height: 2),
                                    Text(w.etapa, style: const TextStyle(color: M3.muted, fontSize: 12, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                              const Glyph('chevron_right', size: 18, color: M3.muted),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (done >= 28)
            PrimaryAction(
              label: 'Programa completado · ver mi recorrido',
              icon: 'check_circle',
              onPressed: () => Navigator.pushNamed(context, '/program/deja/completed'),
            )
          else
            PrimaryAction(
              label: 'Continuar · ${data.days[day].title} · ${data.days[day].minutes} min',
              icon: 'play_arrow',
              onPressed: () => Navigator.pushNamed(
                context, '/program/deja/player', arguments: done,
              ),
            ),
          const Text(
            'Guía de Mantralia · No es una grabación oficial',
            textAlign: TextAlign.center,
            style: TextStyle(color: M3.muted, fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class ProgramWeekScreen extends StatelessWidget {
  const ProgramWeekScreen({super.key, required this.preferences, required this.weekIndex});
  final Preferences preferences;
  final int weekIndex;

  @override
  Widget build(BuildContext context) {
    final index = weekIndex.clamp(0, 3);
    final week = dispensaWeeks[index];
    final done = preferences.journeyCount('deja').clamp(0, 28);
    final total = week.days.fold<int>(0, (sum, d) => sum + d.minutes);
    final completed = (done - index * 7).clamp(0, 7);
    final locked = index > 0 && done < index * 7;
    final next = completed == 7 ? 0 : completed;
    final nextDay = week.days[next];
    final action = locked ? 'Probar' : completed == 7 ? 'Repetir' : 'Empezar';
    return Celestial(
      tint: const [Color(0xFF684D47), Color(0xFF3C536C), Color(0xFF50475E), Color(0xFF316669)][index],
      child: ScreenScroll(
        gap: 16,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          DetailHeader(title: 'SEMANA ${week.number} DE 4', actionIcon: 'close', onAction: () => Navigator.pop(context)),
          Text(week.etapa, style: const TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
          Text(week.title, style: const TextStyle(color: M3.ink, fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.6, height: 1.08)),
          Text(week.description, style: const TextStyle(color: M3.body, fontSize: 15, fontWeight: FontWeight.w500, height: 1.4)),
          Panel(
            padding: const EdgeInsets.all(14),
            radius: 20,
            children: [
              Row(
                children: [
                  Text('$completed/7', style: const TextStyle(color: M3.ink, fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 8),
                  const Text('DÍAS', style: TextStyle(color: M3.muted, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  const Spacer(),
                  Container(
                    height: 26,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: M3.accentSoft, borderRadius: BorderRadius.circular(13)),
                    child: Text(locked ? 'Vista previa' : 'Tu ritmo esta semana', style: const TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var d = 1; d <= 7; d++)
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: d <= completed ? M3.accent : M3.surfaceElevated,
                              border: Border.all(color: d <= completed ? M3.accent : M3.border),
                            ),
                            child: Text(
                              'D$d',
                              style: TextStyle(color: d <= completed ? M3.onAccent : M3.muted, fontSize: 11, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                locked
                    ? 'Puedes probar cualquiera de las siete prácticas. Completa la semana ${week.number - 1} para registrar tu avance en esta etapa.'
                    : 'Continúa cuando tengas un momento tranquilo. Puedes repetir cualquier sesión.',
                style: const TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w500, height: 1.35),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle('Plan de esta semana', trailing: '$total min en total'),
              const SizedBox(height: 8),
              Panel(
                children: [
                  for (final d in week.days)
                    ListRow(
                      icon: d.day <= completed ? 'check_circle' : 'play_circle',
                      title: d.title,
                      subtitle: 'Día ${d.day} · ${d.minutes} min',
                      onTap: () => Navigator.pushNamed(context, '/program/deja/player', arguments: index * 7 + d.day - 1),
                    ),
                ],
              ),
            ],
          ),
          PrimaryAction(
            label: '$action ${nextDay.title} · ${nextDay.minutes} min',
            icon: 'play_arrow',
            onPressed: () => Navigator.pushNamed(
              context, '/program/deja/player', arguments: index * 7 + next,
            ),
          ),
        ],
      ),
    );
  }
}

class SilvaSessionsScreen extends StatelessWidget {
  const SilvaSessionsScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: preferences, builder: (context, _) {
      final completed = preferences.silvaCompleted;
      final done = completed.length;
      return Celestial(
        tint: const Color(0xFF50475E),
        child: ScreenScroll(
          gap: 14,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            DetailHeader(title: 'MÉTODO SILVA', actionIcon: 'close', onAction: () => Navigator.pop(context)),
            const PageHeader(
              title: 'Diez meditaciones',
              subtitle: 'Meditaciones guiadas',
            ),
            Text(
              '$done de 10 completadas  ·  ${done * 10} %',
              style: const TextStyle(color: M3.mint, fontSize: 13, fontWeight: FontWeight.w700),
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
            Panel(
              children: [
                for (final s in silvaSessions)
                  ListRow(
                    icon: completed.contains(s.day) ? 'check_circle' : 'play_circle',
                    iconColor: s.day == done + 1 ? M3.accent : M3.muted,
                    title: '${s.day.toString().padLeft(2, '0')} · ${s.title}',
                    subtitle: '${s.minutes} min',
                    onTap: () => Navigator.pushNamed(context, '/silva/player', arguments: s.day - 1),
                  ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class ProgramIntroScreen extends StatelessWidget {
  const ProgramIntroScreen({super.key, required this.preferences, required this.program});
  final Preferences preferences;
  final String program;

  @override
  Widget build(BuildContext context) {
    final silva = program == 'silva';
    return Celestial(
      tint: silva ? const Color(0xFF3B6260) : const Color(0xFF444770),
      child: ScreenScroll(
        gap: 16,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          DetailHeader(title: 'PROGRAMA GUIADO', actionIcon: 'close', onAction: () => Navigator.pop(context)),
          Text(silva ? '10 SESIONES  ·  VISUALIZACIÓN' : '4 SEMANAS  ·  28 PRÁCTICAS', style: const TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1)),
          Text(
            silva ? 'Método Silva' : 'Deja de ser tú',
            style: const TextStyle(color: M3.ink, fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -0.8, height: 1.05),
          ),
          Text(
            silva ? 'Inspirado en José Silva' : 'Inspirado en Joe Dispenza',
            style: TextStyle(color: silva ? M3.gold : M3.accent, fontSize: 15, fontWeight: FontWeight.w700),
          ),
          Text(
            silva ? 'Relajarte y construir una imagen mental clara.' : 'Observar un hábito y ensayar otra respuesta.',
            style: const TextStyle(color: M3.body, fontSize: 15, fontWeight: FontWeight.w500, height: 1.4),
          ),
          Cover(
            image: silva ? 'program_silva_intro' : 'program_deja_intro',
            height: 190,
            padding: const EdgeInsets.all(15),
            borderColor: M3.border,
            align: Alignment.bottomLeft,
            child: Text(
              'Tu primera práctica',
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.4),
            ),
          ),
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            radius: 20,
            children: [
              for (final step in silva
                  ? const ['Acomódate y cierra los ojos', 'Cuenta despacio de tres a uno', 'Imagina un objeto familiar']
                  : const ['Prepara un lugar tranquilo', 'Observa cómo respiras', 'Anota una reacción habitual'])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Text(
                        '0${(silva ? ['Acomódate y cierra los ojos', 'Cuenta despacio de tres a uno', 'Imagina un objeto familiar'] : ['Prepara un lugar tranquilo', 'Observa cómo respiras', 'Anota una reacción habitual']).indexOf(step) + 1}',
                        style: TextStyle(color: silva ? M3.gold : M3.accent, fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(step, style: const TextStyle(color: M3.ink, fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          PrimaryAction(
            label: silva ? 'Empezar la sesión 1 · 8 min' : 'Empezar el día 1 · 8 min',
            icon: 'play_arrow',
            onPressed: () => Navigator.pushReplacementNamed(
              context, silva ? '/silva/player' : '/program/deja/player', arguments: 0,
            ),
          ),
          const Text(
            'Guía de Mantralia · No es una grabación oficial',
            textAlign: TextAlign.center,
            style: TextStyle(color: M3.muted, fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
