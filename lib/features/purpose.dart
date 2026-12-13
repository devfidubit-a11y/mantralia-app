import 'package:flutter/material.dart';

import '../app.dart';
import '../core/commitment.dart';
import '../core/design.dart';
import '../core/preferences.dart';
import '../l10n/app_text.dart';

enum PurposeStep {
  start,
  belief,
  intention,
  pause,
  ikigai,
  clues,
  action,
  saved,
}

class PurposeFlow extends StatefulWidget {
  const PurposeFlow({
    super.key,
    required this.preferences,
    this.initialStep = PurposeStep.start,
    this.entry,
    this.returnFromFirstStep = false,
  });
  final Preferences preferences;
  final PurposeStep initialStep;
  final JournalEntry? entry;
  final bool returnFromFirstStep;

  @override
  State<PurposeFlow> createState() => _PurposeFlowState();
}

class _PurposeFlowState extends State<PurposeFlow> {
  late PurposeStep step;
  PurposePath path = PurposePath.metaphysics;
  final customBelief = TextEditingController();
  final intention = TextEditingController();
  final clues = List.generate(3, (_) => TextEditingController());
  final action = TextEditingController();
  final customFieldKey = GlobalKey();
  String? selectedBelief;
  DateTime? when;
  bool remind = false;
  bool saving = false;
  String? error;
  JournalEntry? savedEntry;
  JournalEntry? editingEntry;

  static const beliefs = [
    (
      'No estoy listo todavía',
      'Estoy esperando sentirme completamente seguro.',
    ),
    ('Para mí es más difícil', 'Me comparo y dejo de intentarlo.'),
    ('Si fallo, todo pierde sentido', 'Me cuesta dar un paso sin garantías.'),
    ('Quiero explorar otra idea', 'Prefiero ponerlo en mis propias palabras.'),
  ];

  Iterable<TextEditingController> get controllers => [
    customBelief,
    intention,
    ...clues,
    action,
  ];
  String get belief => selectedBelief == beliefs.last.$1
      ? customBelief.text.trim()
      : selectedBelief ?? '';
  bool get validMoment => when?.isAfter(DateTime.now()) ?? false;

  @override
  void initState() {
    super.initState();
    step = widget.initialStep;
    path = [PurposeStep.ikigai, PurposeStep.clues].contains(step)
        ? PurposePath.ikigai
        : PurposePath.metaphysics;
    editingEntry = widget.entry;
    final value = widget.entry?.commitment;
    if (value != null) {
      path = value.path;
      selectedBelief = beliefs.take(3).any((b) => b.$1 == value.belief)
          ? value.belief
          : beliefs.last.$1;
      customBelief.text = value.belief ?? '';
      intention.text = value.intention ?? '';
      for (var i = 0; i < clues.length && i < value.clues.length; i++) {
        clues[i].text = value.clues[i];
      }
      action.text = value.action;
      when = value.when;
      remind = value.reminderId != null;
      savedEntry = widget.entry;
    }
    for (final controller in controllers) {
      controller.addListener(refresh);
    }
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void go(PurposeStep next) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      step = next;
      error = null;
    });
  }

  void leave() => openMain(context, '/home', clearHistory: true);

  void back() {
    if (saving) return;
    if (step == PurposeStep.saved) {
      leave();
      return;
    }
    go(switch (step) {
      PurposeStep.belief || PurposeStep.ikigai => PurposeStep.start,
      PurposeStep.intention => PurposeStep.belief,
      PurposeStep.pause => PurposeStep.intention,
      PurposeStep.clues => PurposeStep.ikigai,
      PurposeStep.action =>
        path == PurposePath.metaphysics ? PurposeStep.pause : PurposeStep.clues,
      _ => PurposeStep.start,
    });
  }

  void choosePath(PurposePath chosen) {
    path = chosen;
    go(
      chosen == PurposePath.metaphysics
          ? PurposeStep.belief
          : PurposeStep.ikigai,
    );
  }

  Future<void> writeBelief() async {
    setState(() => selectedBelief = beliefs.last.$1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = customFieldKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 200),
        );
      }
    });
  }

  Future<void> chooseMoment() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    final initial = when != null && when!.isAfter(now)
        ? when!
        : now.add(const Duration(hours: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateUtils.dateOnly(now),
      lastDate: DateTime(now.year + 5),
      helpText: '¿Qué día quieres dar este paso?',
      confirmText: 'Aceptar',
      cancelText: 'Cancelar',
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      helpText: 'Elige un momento para ti',
      confirmText: 'Aceptar',
      cancelText: 'Cancelar',
    );
    if (time == null || !mounted) return;
    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      when = selected;
      error = selected.isAfter(DateTime.now())
          ? null
          : 'Elige un momento que todavía no haya pasado.';
    });
  }

  Future<void> save() async {
    if (saving || action.text.trim().isEmpty || !validMoment) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final entry = await widget.preferences.savePurpose(
        PurposeCommitment(
          path: path,
          action: action.text.trim(),
          when: when!,
          belief: path == PurposePath.metaphysics ? belief : null,
          intention: path == PurposePath.metaphysics
              ? intention.text.trim()
              : null,
          clues: path == PurposePath.ikigai
              ? clues.map((c) => c.text.trim()).toList()
              : const [],
        ),
        remind: remind,
        previous: editingEntry,
      );
      if (mounted) {
        setState(() {
          savedEntry = entry;
          editingEntry = entry;
        });
        go(PurposeStep.saved);
      }
    } catch (failure) {
      if (mounted) {
        setState(() {
          error =
              '${failure is StateError ? failure.message : 'No pudimos guardar el compromiso.'} Tu texto sigue aquí; puedes volver a intentarlo.';
        });
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = step == PurposeStep.pause;
    final canReturn =
        step == PurposeStep.start ||
        (widget.returnFromFirstStep && step == widget.initialStep);
    return PopScope(
      canPop: canReturn && !saving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) back();
      },
      child: ScreenFrame(
        key: ValueKey(step),
        color: dark ? practiceBackground : background,
        footer: footer(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(
              label: switch (step) {
                PurposeStep.start => 'INTENCIÓN Y PROPÓSITO',
                PurposeStep.belief => 'METAFÍSICA · 1 DE 3',
                PurposeStep.intention => 'METAFÍSICA · 2 DE 3',
                PurposeStep.pause => 'METAFÍSICA · 3 DE 3',
                PurposeStep.ikigai => 'IKIGAI · 1 DE 2',
                PurposeStep.clues => 'IKIGAI · 2 DE 2',
                PurposeStep.action => 'INTEGRAR · UN PASO REAL',
                PurposeStep.saved => 'INTENCIÓN · SENTIDO · ACCIÓN',
              },
              light: dark,
              onBack: saving
                  ? null
                  : () {
                      if (canReturn) {
                        Navigator.canPop(context)
                            ? Navigator.pop(context)
                            : leave();
                      } else {
                        back();
                      }
                    },
            ),
            const SizedBox(height: 20),
            ...content(),
            if (error != null) ...[
              const SizedBox(height: 16),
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
      ),
    );
  }

  List<Widget> intro(String title, String description) => [
    Heading(title),
    const SizedBox(height: 11),
    Text(description, style: const TextStyle(fontSize: 15, height: 1.4)),
    const SizedBox(height: 20),
  ];

  List<Widget> content() => switch (step) {
    PurposeStep.start => [
      ...intro(
        'Lo que sueñas merece un rumbo.',
        'A veces quieres cambiar algo, pero no sabes por dónde empezar. Hoy basta un primer paso.',
      ),
      PurposePhoto(
        asset: 'purpose-metaphysics.jpg',
        eyebrow: 'METAFÍSICA · INTENCIÓN',
        title: 'Escucha lo que crees.',
        copy: 'Creencias, intención y gratitud.',
        onTap: () => choosePath(PurposePath.metaphysics),
      ),
      const SizedBox(height: 14),
      PurposePhoto(
        asset: 'purpose-ikigai.jpg',
        eyebrow: 'IKIGAI · SENTIDO COTIDIANO',
        title: 'Vuelve a lo que te mueve.',
        copy: 'Encuentra una pequeña razón para hoy.',
        onTap: () => choosePath(PurposePath.ikigai),
      ),
    ],
    PurposeStep.belief => [
      ...intro(
        '¿Qué historia te estás contando?',
        'Una idea repetida puede influir en tus decisiones. Elige la que se parece a tu momento.',
      ),
      for (final choice in beliefs)
        ChoiceTile(
          choice.$1,
          subtitle: choice.$2,
          icon: Icons.radio_button_unchecked,
          selected: selectedBelief == choice.$1,
          onTap: () {
            if (choice == beliefs.last) {
              writeBelief();
            } else {
              setState(() => selectedBelief = choice.$1);
            }
          },
        ),
      if (selectedBelief == beliefs.last.$1)
        field(
          'Mi creencia, con mis palabras',
          'Una idea que noto en mí…',
          customBelief,
          key: customFieldKey,
        ),
      const PurposeNote(
        'Reconocer ya es un comienzo.',
        'Aquí puedes mirar una creencia con curiosidad, sin juzgarte.',
      ),
    ],
    PurposeStep.intention => [
      ...intro(
        'Abre espacio a otra posibilidad.',
        'No necesitas convencerte de algo que no sientes. Escribe una frase honesta que puedas poner en práctica.',
      ),
      const PurposeNote(
        'Prueba una mirada más amable.',
        'En lugar de «debo tenerlo todo resuelto», prueba «puedo aprender mientras avanzo».',
      ),
      const SizedBox(height: 14),
      field(
        'Mi intención para este momento',
        'Hoy elijo…',
        intention,
        lines: 4,
      ),
      const PurposeHint(
        Icons.spa_outlined,
        'Que te pertenezca',
        'Habla de lo que tú puedes elegir.',
      ),
      const PurposeHint(
        Icons.directions_walk_outlined,
        'Que se pueda vivir',
        'Conecta la frase con una acción posible.',
      ),
      const SizedBox(height: 14),
      Text(
        context.t(
          'La intención orienta tu atención. El siguiente paso lo eliges tú.',
        ),
        style: TextStyle(fontSize: 14),
      ),
    ],
    PurposeStep.pause => [
      ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: 382 / 156,
          child: Image.asset(
            'assets/images/purpose-guide.png',
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
        ),
      ),
      const SizedBox(height: 20),
      const Heading('Deja que tu intención tome forma.'),
      const SizedBox(height: 20),
      for (final stage in const [
        (
          '01  Vuelve a ti',
          'Siente el apoyo de tus pies. Suelta los hombros y permite que la respiración siga su ritmo.',
        ),
        (
          '02  Dale un lugar',
          'Lee tu intención en silencio. Imagina un momento cotidiano en el que podrías vivirla.',
        ),
        (
          '03  Agradece y actúa',
          'Reconoce algo que agradeces. Elige un gesto que dependa de ti para vivir tu intención hoy.',
        ),
      ]) ...[
        Text(
          stage.$1,
          style: const TextStyle(
            color: Color(0xFFC4B9FF),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          stage.$2,
          style: const TextStyle(color: ink, fontSize: 17, height: 1.45),
        ),
        const SizedBox(height: 18),
      ],
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: raisedSurface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          intention.text,
          style: const TextStyle(color: ink, fontSize: 16),
        ),
      ),
    ],
    PurposeStep.ikigai => [
      ...intro(
        'Tu sentido también vive en lo pequeño.',
        'Puede estar en crear, cuidar, aprender o compartir. Empieza por algo que ya te importa.',
      ),
      const PurposePhoto(
        asset: 'purpose-presence.jpg',
        eyebrow: 'UNA PISTA PARA HOY',
        title: '¿Cuándo te sientes\nmás tú?',
        copy: 'Recuerda un momento, no una vida perfecta.',
        height: 242,
      ),
      const SizedBox(height: 14),
      const PurposeHint(
        Icons.favorite_border,
        'Algo que disfrutas',
        'Lo que haces con gusto, aunque nadie lo vea.',
      ),
      const PurposeHint(
        Icons.people_outline,
        'Un vínculo que cuidas',
        'Personas, comunidad o una causa cercana.',
      ),
      const SizedBox(height: 14),
      Text(
        context.t(
          'Tu respuesta puede cambiar. Hoy solo estás escuchando una pista.',
        ),
        style: TextStyle(fontSize: 14),
      ),
    ],
    PurposeStep.clues => [
      ...intro(
        'Escucha las pistas de tu día.',
        'Escribe lo primero que aparezca. Una palabra puede bastar; puedes dejar preguntas abiertas.',
      ),
      field(
        '01 · ¿Qué disfruto de verdad?',
        'Un momento en el que pierdo la noción del tiempo…',
        clues[0],
      ),
      field(
        '02 · ¿Qué me gusta aprender o aportar?',
        'Algo que hago, o que me gustaría empezar…',
        clues[1],
      ),
      field(
        '03 · ¿Qué o a quién quiero cuidar?',
        'Un vínculo, una causa o una parte de mi vida…',
        clues[2],
      ),
      const PurposeNote(
        'Busca una conexión pequeña.',
        'Elige una pista que quieras cuidar esta semana. No hace falta responderlo todo.',
      ),
    ],
    PurposeStep.action => [
      ...intro(
        'Dale un lugar en tu vida.',
        'Convierte tu intención o una pista de tu ikigai en algo pequeño que puedas hacer.',
      ),
      field(
        'Mi siguiente paso',
        'Una acción concreta que dependa de mí…',
        action,
        lines: 4,
      ),
      Text(
        context.t('¿Cuándo quiero hacerlo?'),
        style: TextStyle(color: ink, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        key: const ValueKey('choose-moment'),
        onPressed: saving ? null : chooseMoment,
        style: OutlinedButton.styleFrom(
          backgroundColor: raisedSurface,
          foregroundColor: ink,
          side: BorderSide.none,
          minimumSize: const Size(44, 60),
          alignment: Alignment.centerLeft,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: const Icon(Icons.calendar_today_outlined, size: 20),
        label: Text(
          when == null ? 'Elegir un momento' : commitmentMoment(context, when!),
        ),
      ),
      const SizedBox(height: 14),
      Material(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        child: SwitchListTile.adaptive(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          title: Text(
            context.t('Recordármelo'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
          subtitle: Text(
            remind ? 'Te pediremos permiso al guardar.' : 'Solo si tú quieres',
            style: const TextStyle(fontSize: 13),
          ),
          value: remind,
          onChanged: saving ? null : (value) => setState(() => remind = value),
        ),
      ),
      const SizedBox(height: 14),
      const PurposeNote(
        'Que sea posible también cuenta.',
        'Un gesto sencillo que puedas repetir vale más que un plan que hoy te desborda.',
      ),
      const SizedBox(height: 14),
      Text(
        context.t('Se guarda en el diario de este dispositivo.'),
        style: TextStyle(fontSize: 13),
      ),
    ],
    PurposeStep.saved => [
      ...intro(
        'Hoy le diste espacio a lo que importa.',
        'Tu reflexión y tu siguiente paso están en tu diario. Puedes volver a ellos cuando quieras.',
      ),
      Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(Icons.check_circle_outline, color: accent),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.t('Compromiso guardado'),
                  style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      const PurposePhoto(
        asset: 'purpose-close.jpg',
        eyebrow: 'LLEVA ESTO CONTIGO',
        title: 'El sentido se cultiva.\nPaso a paso.',
        copy: 'Tu siguiente gesto también forma parte del camino.',
        height: 230,
      ),
      const SizedBox(height: 14),
      const PurposeNote(
        'No tiene que salir perfecto.',
        'Puedes revisar tu compromiso si tu día cambia. Lo importante es que siga teniendo sentido para ti.',
      ),
    ],
  };

  Widget field(
    String label,
    String hint,
    TextEditingController controller, {
    int lines = 2,
    Key? key,
  }) => Padding(
    key: key,
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            enabled: !saving,
            minLines: lines,
            maxLines: 8,
            maxLength: 500,
            buildCounter: (
              context, {
              required currentLength,
              required isFocused,
              maxLength,
            }) => null,
            decoration: InputDecoration(hintText: hint),
          ),
        ),
      ],
    ),
  );

  Widget footer() {
    final (label, enabled, VoidCallback next) = switch (step) {
      PurposeStep.start => (
        'Explorar mi intención',
        true,
        () => choosePath(PurposePath.metaphysics),
      ),
      PurposeStep.belief => (
        'Continuar con mi elección',
        belief.isNotEmpty,
        () => go(PurposeStep.intention),
      ),
      PurposeStep.intention => (
        'Hacer una pausa con mi intención',
        intention.text.trim().isNotEmpty,
        () => go(PurposeStep.pause),
      ),
      PurposeStep.pause => (
        'Elegir mi siguiente paso',
        true,
        () => go(PurposeStep.action),
      ),
      PurposeStep.ikigai => (
        'Explorar lo que me mueve',
        true,
        () => go(PurposeStep.clues),
      ),
      PurposeStep.clues => (
        'Elegir una acción con sentido',
        clues.any((c) => c.text.trim().isNotEmpty),
        () => go(PurposeStep.action),
      ),
      PurposeStep.action => (
        'Guardar mi compromiso',
        action.text.trim().isNotEmpty && validMoment,
        save,
      ),
      PurposeStep.saved => ('Volver a mi día', savedEntry != null, leave),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(
          label,
          onPressed: enabled && !saving ? next : null,
          light: step == PurposeStep.pause,
          busy: saving,
        ),
        const SizedBox(height: 12),
        switch (step) {
          PurposeStep.start => Text(
            context.t('Puedes elegir cualquiera de los dos caminos'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13),
          ),
          PurposeStep.belief => SecondaryButton(
            'También puedo escribirlo a mi manera',
            onPressed: writeBelief,
          ),
          PurposeStep.intention => SecondaryButton(
            'Volver a mi creencia',
            onPressed: back,
          ),
          PurposeStep.pause => Text(
            context.t('GUÍA ESCRITA · A TU RITMO'),
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 12, letterSpacing: .6),
          ),
          PurposeStep.ikigai => SecondaryButton(
            'Volver a los dos caminos',
            onPressed: () => go(PurposeStep.start),
          ),
          PurposeStep.clues => SecondaryButton(
            'Necesito más tiempo · Volver al inicio',
            onPressed: () => go(PurposeStep.start),
          ),
          PurposeStep.action => SecondaryButton(
            'Terminar sin guardar',
            onPressed: saving ? null : leave,
          ),
          PurposeStep.saved => SecondaryButton(
            'Ver mi compromiso',
            onPressed: () => go(PurposeStep.action),
          ),
        },
      ],
    );
  }
}

String commitmentMoment(BuildContext context, DateTime when) {
  final local = when.toLocal();
  final l10n = MaterialLocalizations.of(context);
  return '${l10n.formatMediumDate(local)} · ${l10n.formatTimeOfDay(TimeOfDay.fromDateTime(local), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}';
}

class PurposePhoto extends StatelessWidget {
  const PurposePhoto({
    super.key,
    required this.asset,
    required this.eyebrow,
    required this.title,
    required this.copy,
    this.height = 184,
    this.onTap,
  });
  final String asset, eyebrow, title, copy;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    child: PhotoCard(
      asset: 'assets/images/$asset',
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height - 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              eyebrow,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                letterSpacing: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            Heading(title, size: 26, color: Colors.white),
            const SizedBox(height: 7),
            Text(
              copy,
              style: const TextStyle(color: Color(0xFFF2F3FF), fontSize: 14),
            ),
          ],
        ),
      ),
    ),
  );
}

class PurposeNote extends StatelessWidget {
  const PurposeNote(this.title, this.copy, {super.key});
  final String title, copy;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: raisedSurface,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ink,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 6),
        Text(copy, style: const TextStyle(fontSize: 14)),
      ],
    ),
  );
}

class PurposeHint extends StatelessWidget {
  const PurposeHint(this.icon, this.title, this.copy, {super.key});
  final IconData icon;
  final String title, copy;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: accent, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(copy, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ],
    ),
  );
}

class CommitmentDetail extends StatelessWidget {
  const CommitmentDetail({
    super.key,
    required this.entry,
    required this.preferences,
  });
  final JournalEntry entry;
  final Preferences preferences;

  @override
  Widget build(BuildContext context) {
    final value = entry.commitment!;
    return ScreenFrame(
      footer: PrimaryButton(
        'Editar mi compromiso',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => PurposeFlow(
              preferences: preferences,
              entry: entry,
              initialStep: PurposeStep.action,
            ),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(
            label: '${value.label.toUpperCase()} · MI DIARIO',
            onBack: () => Navigator.pop(context),
          ),
          const SizedBox(height: 24),
          const Heading('Un paso para lo que importa.'),
          const SizedBox(height: 24),
          PurposeNote('Mi siguiente paso', value.action),
          const SizedBox(height: 14),
          PurposeNote('Mi momento', commitmentMoment(context, value.when)),
          const SizedBox(height: 20),
          if (value.belief != null) ...[
            const Heading('Lo que reconocí', size: 22),
            const SizedBox(height: 8),
            Text(value.belief!),
            const SizedBox(height: 20),
          ],
          if (value.intention != null) ...[
            const Heading('Mi intención', size: 22),
            const SizedBox(height: 8),
            Text(value.intention!),
            const SizedBox(height: 20),
          ],
          for (var i = 0; i < value.clues.length; i++)
            if (value.clues[i].isNotEmpty) ...[
              Heading(
                const [
                  'Lo que disfruto',
                  'Lo que quiero aprender o aportar',
                  'Lo que quiero cuidar',
                ][i],
                size: 22,
              ),
              const SizedBox(height: 8),
              Text(value.clues[i]),
              const SizedBox(height: 20),
            ],
          Text(
            value.reminderId == null
                ? 'Sin recordatorio.'
                : 'Recordatorio activado para el momento elegido.',
            style: const TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 8),
          Text(
            context.t('Guardado en este dispositivo.'),
            style: TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
