import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';
import 'guided.dart';
import 'ritual_page.dart';

typedef ProgramJournalEntry = ({int dayIndex, bool finished});

/// XjvcW y K2B0Q. Los índices de ruta empiezan en cero en ambos programas.
class ProgramSession extends StatelessWidget {
  const ProgramSession(this.silva, this.index, {super.key});
  final bool silva;
  final int index;

  @override
  Widget build(BuildContext context) {
    final sessions = silva
        ? silvaSessions
        : dispensaWeeks.expand((w) => w.days).toList();
    final current = index.clamp(0, sessions.length - 1);
    final session = sessions[current];
    final label = silva
        ? 'Sesión ${current + 1}'
        : 'Semana ${current ~/ 7 + 1}';
    void replace(String route, Object arguments) {
      if (ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pushReplacementNamed(context, route, arguments: arguments);
      }
    }

    void openJournal({required bool finished}) => replace(
      silva ? '/silva/diary' : '/diary',
      (dayIndex: current, finished: finished),
    );

    void finishSession() => openJournal(finished: true);

    final upcoming = sessions.skip(current + 1).take(3).toList();
    final artSize = (MediaQuery.sizeOf(context).height * .24).clamp(
      120.0,
      230.0,
    );

    Widget upcomingTile(int position, VoidCallback onTap) {
      final nextSession = upcoming[position];
      return Tile(
        nextSession.title,
        number: position + 1,
        detail:
            '${silva ? "Sesión ${nextSession.day}" : "Semana ${(current + position + 1) ~/ 7 + 1}"} · ${nextSession.minutes} min',
        tap: onTap,
      );
    }

    void play(int position) => replace(
      silva ? '/silva/player' : '/program/deja/player',
      current + position + 1,
    );

    return Celestial(
      tint: silva ? const Color(0xff384f66) : const Color(0xff293856),
      child: ScreenScroll(
        gap: 10,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
        children: [
          Row(
            children: [
              const BackButton(),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${label.toUpperCase()} · PRÁCTICA DE HOY',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: M3.accent,
                        letterSpacing: 1,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      silva
                          ? 'Método Silva · Mantralia'
                          : 'Deja de ser tú · 4 semanas',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Ir al diario',
                icon: const Icon(Icons.edit_note),
                onPressed: () => openJournal(finished: false),
              ),
            ],
          ),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Image.asset(
                silva
                    ? 'assets/m3/silva_session.webp'
                    : 'assets/m3/deja_session.webp',
                width: artSize,
                height: artSize,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Text(
            session.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: M3.ink,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${silva ? "Visualización" : "Meditación"} en silencio · ${session.minutes} min',
            textAlign: TextAlign.center,
          ),
          Countdown(session.minutes, finishSession, compact: true),
          JourneyButton('Terminar y escribir', finishSession),
          if (upcoming.isNotEmpty) ...[
            const SectionTitle('A continuación'),
            upcomingTile(0, () => play(0)),
            if (upcoming.length > 1)
              TextButton.icon(
                icon: const Icon(Icons.queue_music),
                onPressed: () async {
                  final position = await showDialog<int>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('A continuación'),
                      scrollable: true,
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 8,
                        children: [
                          for (var i = 0; i < upcoming.length; i++)
                            upcomingTile(i, () => Navigator.pop(context, i)),
                        ],
                      ),
                    ),
                  );
                  if (context.mounted && position != null) play(position);
                },
                label: const Text('Lista de reproducción'),
              ),
          ],
        ],
      ),
    );
  }
}

class SilvaDiary extends StatefulWidget {
  const SilvaDiary(this.p, this.index, {super.key, this.finished = false});
  final Preferences p;
  final int index;
  final bool finished;
  @override
  State<SilvaDiary> createState() => _SilvaDiaryState();
}

class _SilvaDiaryState extends State<SilvaDiary> with JourneySave<SilvaDiary> {
  String note = '';
  @override
  Widget build(BuildContext context) {
    final i = widget.index.clamp(0, silvaSessions.length - 1);
    final session = silvaSessions[i];
    final progress = widget.finished
        ? widget.p.silvaProgress(session.day)
        : const <String, Object>{};
    final done = widget.p.silvaCompleted.length;
    final completed = widget.p.silvaCompleted;
    if (widget.finished) completed.add(session.day);
    final next = silvaSessions
        .where((item) => !completed.contains(item.day))
        .firstOrNull;

    void finish(bool write) => save(
      widget.p,
      'silva_entries',
      write && note.trim().isNotEmpty
          ? {'practice': session.title, 'note': note.trim()}
          : null,
      extra: progress,
      then: () {
        if (progress['silva'] == silvaSessions.length) {
          Navigator.pushReplacementNamed(context, '/silva/completed');
        } else {
          Navigator.pop(context);
        }
      },
    );
    return RitualPage(
      header: 'MI DIARIO',
      image: 'silva_diary',
      imageHeight: 310,
      action: JourneyButton(
        widget.finished ? 'Guardar y volver al programa' : 'Guardar y salir',
        saving ? null : () => finish(true),
      ),
      secondary: TextButton(
        onPressed: saving ? null : () => finish(false),
        child: Text(
          widget.finished
              ? 'Continuar sin guardar la nota'
              : 'Salir sin guardar',
          textAlign: TextAlign.center,
        ),
      ),
      children: [
        Text(
          'SESIÓN ${session.day} · ${session.minutes} MIN',
          style: const TextStyle(color: M3.accent, letterSpacing: 1),
        ),
        Text(
          session.title,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        ),
        const Text(
          '¿Qué imagen quieres recordar?',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
        ),
        NoteField('Nota opcional', note, (value) => note = value, lines: 4),
        Text('$done de 10 sesiones', style: const TextStyle(color: M3.gold)),
        LinearProgressIndicator(value: done / 10, color: M3.gold),
        if (widget.finished && next != null)
          Text('Sigue: ${next.title} · ${next.minutes} min'),
      ],
    );
  }
}

class SilvaComplete extends StatelessWidget {
  const SilvaComplete(this.preferences, {super.key});
  final Preferences preferences;

  @override
  Widget build(BuildContext context) => RitualPage(
    header: 'MI RECORRIDO',
    image: 'silva_complete',
    imageHeight: 435,
    action: JourneyButton(
      preferences.silvaCompleted.length == silvaSessions.length
          ? 'Repetir mi visualización'
          : 'Volver a mis sesiones',
      () => openPage(
        context,
        preferences.silvaCompleted.length == silvaSessions.length
            ? '/silva/visual'
            : '/silva/sessions',
      ),
    ),
    secondary: TextButton(
      onPressed: () => openPage(context, '/programs'),
      child: const Text('Explorar otros programas'),
    ),
    children: [
      Text(
        preferences.silvaCompleted.length == silvaSessions.length
            ? 'PROGRAMA COMPLETADO'
            : 'PROGRAMA EN CURSO',
        style: TextStyle(color: M3.accent, letterSpacing: 1),
      ),
      const Text(
        'Método Silva',
        style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
      ),
      Text(
        preferences.silvaCompleted.length == silvaSessions.length
            ? 'Ya recorriste las diez prácticas. Elige una imagen para tu próxima visualización.'
            : 'Has completado ${preferences.silvaCompleted.length} de ${silvaSessions.length} prácticas.',
        style: TextStyle(fontSize: 16),
      ),
      SizedBox(height: 18),
      Text('10 de 10 sesiones'),
      LinearProgressIndicator(value: 1, color: M3.gold),
    ],
  );
}
