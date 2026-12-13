import 'dart:async';

import 'package:flutter/material.dart';

import '../app.dart';
import '../core/design.dart';
import '../core/preferences.dart';
import '../core/real_action.dart';
import 'practice.dart';
import '../l10n/app_text.dart';

void openAction(BuildContext context, Preferences preferences, String id) =>
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ActionDetail(preferences: preferences, id: id),
      ),
    );

class LumaCard extends StatelessWidget {
  const LumaCard({
    super.key,
    required this.child,
    this.light = false,
    this.glow = false,
  });
  final Widget child;
  final bool light, glow;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: light ? paper : surface,
      borderRadius: BorderRadius.circular(26),
      border: light ? null : Border.all(color: lineColor),
      gradient: glow
          ? const RadialGradient(
              center: Alignment.topRight,
              radius: 1.5,
              colors: [Color(0xFFCDE6D7), Color(0xFFE4EFE9), surface],
            )
          : null,
    ),
    child: DefaultTextStyle.merge(
      style: TextStyle(color: light ? onAccent : ink),
      child: child,
    ),
  );
}

class ExperiencePicker extends StatelessWidget {
  const ExperiencePicker({
    super.key,
    required this.preferences,
    this.program = false,
  });
  final Preferences preferences;
  final bool program;
  @override
  Widget build(BuildContext context) => ScreenFrame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          label: program
              ? 'SIETE EXPERIENCIAS · A TU RITMO'
              : 'UN PASO POSIBLE',
          onBack: () => Navigator.pop(context),
        ),
        const SizedBox(height: 24),
        Heading(
          program
              ? 'Pequeños pasos\npara confiar en ti.'
              : 'Un paso que\nsí depende de ti.',
        ),
        const SizedBox(height: 12),
        Text(
          program
              ? 'Siete experiencias para explorar a tu ritmo. Puedes empezar por cualquiera, sin días consecutivos.'
              : 'Elige una propuesta o escribe la tuya. Una guía es opcional.',
        ),
        const SizedBox(height: 24),
        if (preferences.actions.active != null) ...[
          LumaCard(
            light: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Heading(
                  'Ya tienes un paso elegido.',
                  size: 23,
                  color: onAccent,
                ),
                const SizedBox(height: 10),
                Text(preferences.actions.active!.action),
                const SizedBox(height: 16),
                PrimaryButton(
                  'Retomar mi paso',
                  onPressed: () => openAction(
                    context,
                    preferences,
                    preferences.actions.active!.id,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
        for (final exercise
            in program
                ? actionExercises
                : [actionExercises[0], actionExercises[2], actionExercises[3]])
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Material(
              color: surface,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ActionEditor(
                      preferences: preferences,
                      exercise: exercise,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${program ? '${actionExercises.indexOf(exercise) + 1} / 7 · ' : ''}${exercise.minutes} MIN · GUÍA OPCIONAL',
                        style: const TextStyle(
                          color: accent,
                          fontSize: 11,
                          letterSpacing: .8,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Heading(
                        program
                            ? exercise.title
                            : switch (exercise.id) {
                                'recognize' => 'Quiero sentirme más capaz',
                                'begin' => 'Quiero empezar una tarea',
                                _ => 'Quiero preparar una conversación',
                              },
                        size: 23,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        exercise.description,
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        context.t('Elegir este paso ↗'),
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        PrimaryButton(
          'Escribir mi propio paso',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => ActionEditor(preferences: preferences),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          context.t(
            'Tus registros son privados y se guardan en este dispositivo. No se envían mensajes ni propuestas a terceros.',
          ),
          style: TextStyle(fontSize: 13),
        ),
      ],
    ),
  );
}

class ActionEditor extends StatefulWidget {
  const ActionEditor({
    super.key,
    required this.preferences,
    this.exercise,
    this.existing,
  });
  final Preferences preferences;
  final ActionExercise? exercise;
  final RealAction? existing;
  @override
  State<ActionEditor> createState() => _ActionEditorState();
}

class _ActionEditorState extends State<ActionEditor> {
  final action = TextEditingController(),
      criterion = TextEditingController(),
      trigger = TextEditingController();
  late int minutes;
  bool saving = false;
  String? error;
  @override
  void initState() {
    super.initState();
    action.text = widget.existing?.action ?? widget.exercise?.action ?? '';
    criterion.text =
        widget.existing?.criterion ?? widget.exercise?.criterion ?? '';
    trigger.text = widget.existing?.trigger ?? '';
    minutes = widget.existing?.minutes ?? widget.exercise?.minutes ?? 5;
    action.addListener(refresh);
    criterion.addListener(refresh);
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    action.dispose();
    criterion.dispose();
    trigger.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving) return;
    setState(() {
      saving = true;
      error = null;
    });
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      final item = widget.existing == null
          ? await widget.preferences.actions.select(
              exercise:
                  widget.exercise ??
                  const ActionExercise(
                    'custom',
                    'Mi paso cotidiano',
                    '',
                    '',
                    '',
                    5,
                  ),
              action: action.text,
              criterion: criterion.text,
              trigger: trigger.text,
              minutes: minutes,
            )
          : await widget.preferences.actions.adjust(
              widget.existing!.id,
              action: action.text,
              criterion: criterion.text,
              trigger: trigger.text,
              minutes: minutes,
            );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute<void>(
            builder: (_) =>
                ActionDetail(preferences: widget.preferences, id: item.id),
          ),
        );
      }
    } catch (failure) {
      if (mounted) {
        setState(
          () => error = failure is StateError
              ? failure.message.toString()
              : 'No pudimos guardar el paso. Tu texto sigue aquí.',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(
    footer: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(
          widget.existing == null ? 'Elegir mi paso' : 'Guardar ajustes',
          busy: saving,
          onPressed: action.text.trim().isEmpty || criterion.text.trim().isEmpty
              ? null
              : save,
        ),
        SecondaryButton(
          'Volver sin guardar',
          onPressed: saving ? null : () => Navigator.pop(context),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          label: 'DE LA INTENCIÓN A LA ACCIÓN',
          onBack: saving ? null : () => Navigator.pop(context),
        ),
        const SizedBox(height: 24),
        const Heading('Dale un lugar\nen tu día.'),
        const SizedBox(height: 12),
        Text(
          context.t(
            'Algo concreto, pequeño y bajo tu control. Guardarlo es elegirlo; tú registrarás lo que ocurra después.',
          ),
        ),
        const SizedBox(height: 24),
        _field(
          'Mi acción concreta',
          action,
          '¿Qué voy a hacer?',
          'action-text',
        ),
        _field(
          'Sabré que terminé cuando…',
          criterion,
          'Un criterio pequeño y observable',
          'action-criterion',
        ),
        _field(
          'Cuando ocurra… (opcional)',
          trigger,
          'Después de mi café, al abrir el portátil…',
          'action-trigger',
        ),
        Text(
          context.t('Tiempo orientativo'),
          style: TextStyle(color: ink, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            for (final n in [2, 3, 5, 10])
              ChoiceChip(
                label: Text(context.t('$n min')),
                selected: minutes == n,
                onSelected: saving ? null : (_) => setState(() => minutes = n),
                selectedColor: accent,
                labelStyle: TextStyle(color: minutes == n ? onAccent : ink),
                checkmarkColor: onAccent,
              ),
          ],
        ),
        const SizedBox(height: 20),
        LumaCard(
          light: true,
          child: Text(
            '${trigger.text.trim().isEmpty ? 'Cuando yo elija' : trigger.text.trim()}, haré lo siguiente:\n${action.text.trim().isEmpty ? '[acción concreta]' : action.text.trim()}',
            style: const TextStyle(fontSize: 16, color: onAccent),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          context.t(
            'Sin pruebas, fotografías ni acceso a tus conversaciones. Registrada por ti.',
          ),
          style: TextStyle(fontSize: 13),
        ),
        if (error != null) ...[
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ],
    ),
  );
  Widget _field(
    String label,
    TextEditingController controller,
    String hint,
    String key,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(color: ink, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          key: ValueKey(key),
          controller: controller,
          enabled: !saving,
          minLines: 2,
          maxLines: 6,
          maxLength: 500,
          onChanged: (_) => refresh(),
          decoration: InputDecoration(hintText: hint),
          buildCounter: (
            context, {
            required currentLength,
            required isFocused,
            maxLength,
          }) => null,
        ),
      ],
    ),
  );
}

class ActionDetail extends StatefulWidget {
  const ActionDetail({
    super.key,
    required this.preferences,
    required this.id,
    this.clock,
  });
  final Preferences preferences;
  final String id;
  final DateTime Function()? clock;
  @override
  State<ActionDetail> createState() => _ActionDetailState();
}

class _ActionDetailState extends State<ActionDetail> {
  DateTime get now => widget.clock?.call() ?? DateTime.now();
  bool busy = false;
  String? error;
  Timer? timer;
  DateTime? deadline;
  int seconds = 0;
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> transition(ActionStatus next) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.preferences.actions.transition(widget.id, next);
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'No pudimos guardar el cambio. Puedes volver a intentarlo.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void startTimer(int minutes) {
    timer?.cancel();
    deadline = now.add(Duration(minutes: minutes));
    setState(() => seconds = minutes * 60);
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(
        () => seconds = deadline!
            .difference(now)
            .inSeconds
            .clamp(0, minutes * 60),
      );
      if (seconds == 0) timer?.cancel();
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.preferences.actions,
    builder: (context, _) {
      final item = widget.preferences.actions.byId(widget.id);
      if (item == null) {
        return ScreenFrame(
          footer: SecondaryButton(
            'Volver',
            onPressed: () => Navigator.pop(context),
          ),
          child: const Heading('Este paso ya no está disponible.'),
        );
      }
      final completed = item.status == ActionStatus.completed;
      final closed = completed || item.status == ActionStatus.discarded;
      return ScreenFrame(
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (closed)
              PrimaryButton(
                'Volver a mi día',
                onPressed: () => openMain(context, '/home', clearHistory: true),
              )
            else if (item.status == ActionStatus.paused)
              PrimaryButton(
                'Retomar este paso',
                busy: busy,
                onPressed: () => transition(ActionStatus.inProgress),
              )
            else
              PrimaryButton(
                item.status == ActionStatus.selected
                    ? 'Empezar mi paso'
                    : '¿Cómo me fue?',
                busy: busy,
                onPressed: busy
                    ? null
                    : () {
                        if (item.status == ActionStatus.selected) {
                          transition(ActionStatus.inProgress);
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => ActionReport(
                                preferences: widget.preferences,
                                id: widget.id,
                              ),
                            ),
                          );
                        }
                      },
              ),
            if (!closed)
              SecondaryButton(
                'Volver a mi día',
                onPressed: busy
                    ? null
                    : () => openMain(context, '/home', clearHistory: true),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(
              label: 'MI PASO · ${item.statusLabel.toUpperCase()}',
              onBack: () => Navigator.canPop(context)
                  ? Navigator.pop(context)
                  : Navigator.pushReplacementNamed(context, '/home'),
            ),
            const SizedBox(height: 24),
            Heading(
              completed
                  ? 'Lo que hiciste\ntambién cuenta.'
                  : item.status == ActionStatus.partial
                  ? 'Avanzaste una parte.\nEso también cuenta.'
                  : 'Ve a tu ritmo.',
            ),
            const SizedBox(height: 12),
            Text(
              completed
                  ? 'Registraste una acción que estaba a tu alcance. Puedes terminar aquí.'
                  : 'La preparación es una ayuda, no un requisito.',
            ),
            const SizedBox(height: 24),
            LumaCard(
              light: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.t(
                      '${item.statusLabel.toUpperCase()} · REGISTRADA POR TI',
                    ),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF4F5E43),
                      letterSpacing: .5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Heading(item.action, size: 25, color: onAccent),
                  const SizedBox(height: 14),
                  Text(
                    context.t('Sabré que terminé cuando: ${item.criterion}'),
                    style: const TextStyle(
                      color: Color(0xFF4F5E43),
                      fontSize: 14,
                    ),
                  ),
                  if (item.trigger.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      context.t('Mi momento: ${item.trigger}'),
                      style: const TextStyle(
                        color: Color(0xFF4F5E43),
                        fontSize: 14,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    context.t('${item.minutes} min orientativos'),
                    style: const TextStyle(color: onAccent, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (item.reflection.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Heading('Lo que me ayudó', size: 22),
              const SizedBox(height: 10),
              Text(item.reflection),
            ],
            if (!closed) ...[
              const SizedBox(height: 20),
              ChoiceTile(
                'Prepararme un momento',
                subtitle: 'Abrir una guía escrita opcional',
                icon: Icons.air_rounded,
                selected: false,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => WrittenGuide(
                      practice: practices.first,
                      preferences: widget.preferences,
                    ),
                  ),
                ),
              ),
              ChoiceTile(
                'Ajustar mi paso',
                subtitle: 'Cambiar la acción, el criterio o el momento',
                icon: Icons.tune_rounded,
                selected: false,
                onTap: busy
                    ? null
                    : () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => ActionEditor(
                            preferences: widget.preferences,
                            existing: item,
                          ),
                        ),
                      ),
              ),
              if (item.status == ActionStatus.inProgress ||
                  item.status == ActionStatus.partial) ...[
                const SizedBox(height: 8),
                LumaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.t('TIEMPO OPCIONAL'),
                        style: TextStyle(
                          fontSize: 11,
                          color: accent,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Heading(
                        deadline == null
                            ? '${item.minutes} minutos para tu paso'
                            : '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
                        size: 28,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        deadline != null && seconds == 0
                            ? 'El tiempo terminó. Tú decides qué registrar; la acción sigue en curso.'
                            : 'El temporizador acompaña tu tiempo. No registra la acción como realizada.',
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      SecondaryButton(
                        deadline == null
                            ? 'Activar temporizador'
                            : 'Volver a iniciar el tiempo',
                        onPressed: () => startTimer(item.minutes),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              SecondaryButton(
                'Dejar para otro momento',
                onPressed: busy ? null : () => transition(ActionStatus.paused),
              ),
              SecondaryButton(
                'Descartar este paso',
                onPressed: busy
                    ? null
                    : () async {
                        final yes = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(context.t('¿Dejar este paso?')),
                            content: Text(
                              context.t(
                                'Se conservará en tu historial como descartado. Puedes elegir otro cuando quieras.',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text(context.t('Conservar')),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: Text(context.t('Descartar')),
                              ),
                            ],
                          ),
                        );
                        if (yes == true) {
                          await transition(ActionStatus.discarded);
                        }
                      },
              ),
            ],
            if (error != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class ActionReport extends StatefulWidget {
  const ActionReport({super.key, required this.preferences, required this.id});
  final Preferences preferences;
  final String id;
  @override
  State<ActionReport> createState() => _ActionReportState();
}

class _ActionReportState extends State<ActionReport> {
  ActionStatus? status;
  final reflection = TextEditingController();
  bool saving = false;
  String? error;
  @override
  void dispose() {
    reflection.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (status == null || saving) return;
    if (status == ActionStatus.selected) {
      final current = widget.preferences.actions.byId(widget.id)!;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) =>
              ActionEditor(preferences: widget.preferences, existing: current),
        ),
      );
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      await widget.preferences.actions.transition(
        widget.id,
        status!,
        reflection: reflection.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'No pudimos guardar tu registro. Tu texto sigue aquí; puedes reintentar.',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(
    footer: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(
          status == ActionStatus.selected
              ? 'Ajustar mi paso'
              : 'Guardar mi registro',
          busy: saving,
          onPressed: status == null ? null : save,
        ),
        SecondaryButton(
          'Ahora no',
          onPressed: saving
              ? null
              : () {
                  widget.preferences.actions.dismissCheckIn(widget.id);
                  Navigator.pop(context);
                },
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          label: 'RECONOCER · SIN JUZGAR',
          onBack: saving ? null : () => Navigator.pop(context),
        ),
        const SizedBox(height: 24),
        const Heading('Lo que hiciste\ntambién cuenta.'),
        const SizedBox(height: 12),
        Text(
          context.t(
            '¿Cómo te fue con el paso que elegiste? No hace falta sentirte mejor para reconocerlo.',
          ),
        ),
        const SizedBox(height: 24),
        for (final option in const [
          (
            ActionStatus.completed,
            'Lo hice',
            'Registrar la acción como realizada.',
          ),
          (
            ActionStatus.partial,
            'Avancé una parte',
            'Conservar este avance sin completarlo.',
          ),
          (
            ActionStatus.selected,
            'Quiero ajustarlo',
            'Cambiar o reducir el siguiente paso.',
          ),
        ])
          ChoiceTile(
            option.$2,
            subtitle: option.$3,
            selected: status == option.$1,
            icon: Icons.radio_button_unchecked,
            onTap: saving ? null : () => setState(() => status = option.$1),
          ),
        const SizedBox(height: 16),
        Text(
          context.t('¿Qué te ayudó a hacerlo? (opcional)'),
          style: TextStyle(color: ink, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('action-reflection'),
          controller: reflection,
          enabled: !saving,
          minLines: 3,
          maxLines: 6,
          maxLength: 500,
          decoration: const InputDecoration(
            hintText: 'Una capacidad, una persona o un apoyo…',
          ),
        ),
        const SizedBox(height: 10),
        Text(
          context.t(
            'Registrada por ti. Puedes volver a tu día sin añadir otra tarea.',
          ),
          style: TextStyle(fontSize: 13),
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    ),
  );
}
