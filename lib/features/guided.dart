import 'dart:async';

import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/guides.dart';
import '../core/preferences.dart';
import 'ritual_page.dart';

class Countdown extends StatefulWidget {
  const Countdown(
    this.minutes,
    this.finish, {
    super.key,
    this.autostart = true,
    this.compact = false,
  });
  final int minutes;
  final VoidCallback finish;
  final bool autostart, compact;
  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  Timer? timer;
  int elapsed = 0;
  int get total => widget.minutes * 60;
  @override
  void initState() {
    super.initState();
    if (widget.autostart) start();
  }

  void start() {
    final offset = elapsed;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => elapsed = (offset + t.tick).clamp(0, total));
      if (elapsed == total) {
        t.cancel();
        widget.finish();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String clock(int seconds) =>
      "${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}";
  @override
  Widget build(BuildContext context) {
    final playing = timer?.isActive == true;
    return Column(
      spacing: 10,
      children: [
        if (!widget.compact) ...[
          Text(
            clock(total - elapsed),
            style: const TextStyle(
              fontSize: 40,
              color: M3.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Text(
            'RESTANTES',
            style: TextStyle(color: M3.muted, letterSpacing: 1.2),
          ),
        ],
        LinearProgressIndicator(
          value: elapsed / total,
          color: M3.accent,
          backgroundColor: M3.accentSoft,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(clock(elapsed)), Text(clock(total))],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              tooltip: 'Reiniciar',
              onPressed: () => setState(() {
                timer?.cancel();
                elapsed = 0;
                if (playing) start();
              }),
              icon: const Icon(Icons.replay),
            ),
            if (!widget.autostart && timer == null)
              Flexible(
                child: JourneyButton(
                  'Iniciar pausa · 3 min',
                  () => setState(start),
                ),
              )
            else
              IconButton.filled(
                tooltip: playing ? 'Pausar' : 'Continuar',
                iconSize: 36,
                onPressed: () => setState(() {
                  if (playing) {
                    timer?.cancel();
                  } else {
                    start();
                  }
                }),
                icon: Icon(playing ? Icons.pause : Icons.play_arrow),
              ),
            IconButton(
              tooltip: 'Siguiente',
              onPressed: () {
                timer?.cancel();
                widget.finish();
              },
              icon: const Icon(Icons.skip_next_outlined),
            ),
          ],
        ),
      ],
    );
  }
}

class GuidedPause extends StatefulWidget {
  const GuidedPause(this.preferences, this.id, {super.key});
  final Preferences preferences;
  final String id;
  @override
  State<GuidedPause> createState() => _GuidedPauseState();
}

class _GuidedPauseState extends State<GuidedPause>
    with JourneySave<GuidedPause> {
  int step = 0, choice = -1;
  void go(int i) => setState(() => step = i);
  @override
  Widget build(BuildContext context) {
    final pause = pauses[widget.id]!;
    final art = '${widget.id}$step';
    final height = MediaQuery.sizeOf(context).height;
    final sceneHeight = (height * .33).clamp(120.0, 330.0);
    void back() => go(step - 1);
    void exit() => Navigator.pop(context);
    return StepView(
      first: step == 0,
      back: back,
      child: switch (step) {
        0 => JourneyPage(
          pause.label,
          pause.title,
          pause.intro,
          art: art,
          height: sceneHeight,
          content: [
            for (final (i, text) in pause.steps.indexed)
              Tile(text, number: i + 1),
          ],
          button: 'Comenzar · ${pause.minutes} min',
          next: () => go(1),
          secondary: Text(pause.footer, textAlign: TextAlign.center),
        ),
        1 => JourneyPage(
          pause.label,
          pause.cue,
          pause.guide,
          art: art,
          height: sceneHeight,
          back: back,
          content: [Countdown(pause.minutes, () => go(2))],
          button: 'Finalizar práctica',
          next: () => go(2),
        ),
        _ => JourneyPage(
          pause.label,
          pause.question,
          pause.prompt,
          art: art,
          height: sceneHeight,
          back: back,
          content: [
            Choices(pause.choices, choice, (v) => setState(() => choice = v)),
          ],
          button: 'Guardar en mi diario',
          next: choice < 0 || saving
              ? null
              : () => save(widget.preferences, 'pause_entries', {
                  'practice': pause.title,
                  'answer': pause.choices[choice],
                }, then: exit),
          secondary: TextButton(
            onPressed: exit,
            child: const Text('Terminar sin guardar'),
          ),
        ),
      },
    );
  }
}

class CollectionPage extends StatelessWidget {
  const CollectionPage(this.tao, {super.key});
  final bool tao;
  @override
  Widget build(BuildContext context) {
    final key = tao ? 'tao' : 'actions';
    final list = tao ? taoGuides : actionsGuides;
    return JourneyPage(
      tao ? 'Tao' : 'Prácticas',
      tao ? 'Vivir sin forzar' : 'Haz algo por ti',
      tao ? '¿Qué necesitas hoy?' : '¿Cuánto tiempo tienes?',
      art: key,
      height: 226,
      content: [
        for (final (i, item) in list.indexed)
          Tile(
            item.title,
            detail: item.label.replaceFirst('Práctica  ·  ', ''),
            thumb: '${key}Thumb$i',
            tap: () => openPage(context, '/$key/guide', i),
          ),
        if (tao)
          Tile(
            'El curso del agua',
            detail: 'Práctica guiada · 5 min',
            tap: () => openPage(context, '/pause/water'),
          ),
      ],
    );
  }
}

class GuidePage extends StatefulWidget {
  const GuidePage(this.p, this.tao, this.index, {super.key});
  final Preferences p;
  final bool tao;
  final int index;
  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> with JourneySave<GuidePage> {
  bool diary = false;
  String note = '';
  @override
  Widget build(BuildContext context) {
    final tao = widget.tao;
    final list = tao ? taoGuides : actionsGuides;
    final i = widget.index.clamp(0, list.length - 1);
    final item = list[i];
    void exit() => Navigator.pop(context);
    void back() => setState(() => diary = false);
    if (diary) {
      return StepView(
        first: false,
        back: back,
        child: JourneyPage(
          'Tao · Diario',
          '¿Qué te llevas de hoy?',
          item.title,
          art: 'taoNote',
          back: back,
          content: [
            NoteField(
              'Una nota para ti · Opcional',
              note,
              (v) => setState(() => note = v),
              hint: 'Hoy quiero recordar…',
              lines: 4,
            ),
            Tile(
              'Elegir un paso para hoy',
              tap: () => openPage(context, '/actions'),
            ),
          ],
          button: 'Guardar en mi diario',
          next: saving || note.trim().isEmpty
              ? null
              : () => save(widget.p, 'tao_entries', {
                  'practice': item.title,
                  'note': note.trim(),
                }, then: exit),
          secondary: TextButton(
            onPressed: exit,
            child: const Text('Terminar sin guardar'),
          ),
        ),
      );
    }
    return JourneyPage(
      item.label,
      item.title,
      item.question,
      art: "${tao ? 'tao' : 'actions'}$i",
      height: 414,
      content: [
        for (final (n, text) in item.steps.indexed)
          Tile(text, number: n + 1, active: n == 0),
      ],
      button: tao ? 'Elegir un paso para hoy' : 'Empezar mi paso',
      next: () => tao
          ? setState(() => diary = true)
          : openPage(context, '/actions/step', i),
      secondary: TextButton(
        onPressed: exit,
        child: Text(tao ? 'Ver las cinco prácticas' : 'Elegir otra práctica'),
      ),
    );
  }
}

class ActionStep extends StatefulWidget {
  const ActionStep(this.p, this.index, {super.key, this.initialTask});
  final String? initialTask;
  final Preferences p;
  final int index;
  @override
  State<ActionStep> createState() => _ActionStepState();
}

class _ActionStepState extends State<ActionStep> with JourneySave<ActionStep> {
  static const outcomes = ['Lo hice', 'Avancé una parte', 'Hoy no pude'];
  late final i = widget.index.clamp(0, actionsGuides.length - 1);
  late final guide = actionsGuides[i];
  late String task =
      widget.initialTask ??
      (i == 2 ? 'Abrir el archivo y escribir tres ideas.' : guide.steps.first);
  int stage = 0, choice = -1;
  bool editing = false;
  String note = '';
  void go(int n) => setState(() => stage = n);
  void home() => finishAt(context, '/home');
  @override
  Widget build(BuildContext context) {
    void back() => go(0);
    final done = choice == 0;
    return StepView(
      first: stage == 0 || stage >= 2,
      back: back,
      child: switch (stage) {
        0 => JourneyPage(
          'Mi paso',
          'Tu primer paso',
          'Hasta ${guide.label.split('·').last.trim()}',
          art: 'step',
          content: [
            if (editing)
              NoteField('Mi paso de hoy', task, (v) => setState(() => task = v))
            else
              Tile(task),
            TextButton(
              onPressed: () => setState(() => editing = !editing),
              child: Text(editing ? 'Aceptar cambios' : 'Cambiar este paso'),
            ),
            Text(
              widget.initialTask != null
                  ? 'Dedica cinco minutos al paso que elegiste.'
                  : i == 2
                  ? 'Si cuesta, empieza solo por abrirlo.'
                  : guide.question,
            ),
          ],
          button: 'Empezar ahora',
          next: task.trim().isEmpty ? null : () => go(1),
          secondary: TextButton(
            onPressed: home,
            child: const Text('Dejarlo para después'),
          ),
        ),
        1 => JourneyPage(
          'Revisar mi paso',
          '¿Cómo te fue?',
          task.trim(),
          art: 'review',
          back: back,
          content: [
            Choices(outcomes, choice, (v) => setState(() => choice = v)),
            NoteField(
              'Nota opcional',
              note,
              (v) => note = v,
              hint: '¿Qué te ayudó o qué cambiarías?',
            ),
          ],
          button: 'Guardar y volver a Hoy',
          next: choice < 0 || saving
              ? null
              : () => save(widget.p, 'action_entries', {
                  'task': task.trim(),
                  'outcome': outcomes[choice],
                  'note': note.trim(),
                }, then: () => go(choice == 2 ? 3 : 2)),
          secondary: TextButton(
            onPressed: home,
            child: const Text('Volver sin guardar'),
          ),
        ),
        2 => JourneyPage(
          'Mi paso',
          done ? 'Paso registrado' : 'Avance guardado',
          done ? 'Diste el primer paso' : 'Tu avance cuenta',
          art: done ? 'done' : 'partial',
          content: [
            Tile(
              task.trim(),
              detail: done
                  ? 'Puedes cerrar aquí por hoy.'
                  : 'Puedes retomarlo cuando quieras.',
            ),
          ],
          button: done ? 'Volver a Hoy' : 'Simplificar mi paso',
          next: done ? home : () => go(3),
          secondary: TextButton(
            onPressed: done
                ? () => openPage(context, '/actions/history')
                : home,
            child: Text(done ? 'Ver mis pasos' : 'Dejarlo por hoy'),
          ),
        ),
        _ => JourneyPage(
          'Mi paso',
          'Ajustar mi paso',
          'Un paso más pequeño',
          art: 'adjust',
          content: [Tile(guide.steps.first, detail: 'El resto puede esperar.')],
          button: 'Probar este paso',
          next: () => setState(() {
            task = guide.steps.first;
            editing = true;
            choice = -1;
            stage = 0;
            note = '';
          }),
          secondary: TextButton(
            onPressed: () => finishAt(context, '/actions'),
            child: const Text('Elegir otra práctica'),
          ),
        ),
      },
    );
  }
}

class ActionHistory extends StatelessWidget {
  const ActionHistory(this.p, {super.key});
  final Preferences p;
  @override
  Widget build(BuildContext context) {
    final entries = notes(p, 'action_entries');
    return JourneyPage(
      'Mis pasos',
      'Mis pasos',
      entries.isEmpty
          ? 'Aún no has registrado pasos.'
          : 'Tus intentos, del más reciente al más antiguo.',
      content: [
        for (final e in entries)
          Tile(
            e['task'].toString(),
            detail: [
              e['outcome'],
              e['note'],
            ].whereType<String>().join('\n').trim(),
          ),
      ],
      button: 'Elegir una práctica',
      next: () => openPage(context, '/actions'),
    );
  }
}
