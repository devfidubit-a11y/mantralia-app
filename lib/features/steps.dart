import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/design.dart';
import '../core/preferences.dart';
import 'actions.dart';
import 'purpose.dart';
import '../l10n/app_text.dart';

Widget _symbol(String name, {double size = 22, Color color = editorialBlue}) =>
    SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      excludeFromSemantics: true,
    );

class StepsContent extends StatefulWidget {
  const StepsContent({
    super.key,
    required this.preferences,
    required this.notes,
    required this.onSection,
    required this.onHome,
    required this.onProgress,
  });

  final Preferences preferences;
  final bool notes;
  final ValueChanged<bool> onSection;
  final VoidCallback onHome, onProgress;

  @override
  State<StepsContent> createState() => _StepsContentState();
}

class _StepsContentState extends State<StepsContent> {
  String query = '';
  bool showCompleted = false;
  Preferences get prefs => widget.preferences;

  @override
  Widget build(BuildContext context) {
    final notes = widget.notes;
    final entries = prefs.journal;
    final savedNotes = entries
        .where((e) => !e.task && (e.commitment == null || e.note.isNotEmpty))
        .toList();
    final matches = savedNotes.where(
      (e) => '${e.practice} ${e.note} ${e.feeling ?? ''}'
          .toLowerCase()
          .contains(query.trim().toLowerCase()),
    );
    final pending = entries
        .where((e) => (e.task && !e.done) || e.commitment != null)
        .toList();
    final completed = entries.where((e) => e.task && e.done).toList();
    final actions = prefs.actions.items;
    return _StepsTheme(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Mark pinned to the bar's center; the label and the back
                // button float on either side without shifting it.
                SvgPicture.asset(
                  'assets/brand/mark-light.svg',
                  width: 26,
                  excludeFromSemantics: true,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    tooltip: 'Volver a Hoy',
                    onPressed: widget.onHome,
                    icon: _symbol('chevron-left'),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                    width: 96,
                    child: Text(
                      context.t('Tu espacio'),
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: editorialMuted),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              const Heading('Mis pasos', color: editorialInk, size: 36),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: editorialPrimary,
                  minimumSize: const Size(44, 44),
                ),
                onPressed: prefs.journalLoadFailed
                    ? null
                    : () => editStep(context, prefs, notes: notes),
                icon: _symbol(
                  notes ? 'notebook-pen' : 'list-checks',
                  size: 18,
                  color: Colors.white,
                ),
                label: Text(context.t(notes ? 'Anotar' : 'Añadir tarea')),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            context.t('Lo que escribes y lo que quieres hacer.'),
            style: TextStyle(color: editorialMuted),
          ),
          const SizedBox(height: 16),
          DecoratedBox(
            decoration: BoxDecoration(
              color: editorialBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: editorialLine),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  for (final (isNotes, label) in [
                    (false, 'Pendientes'),
                    (true, 'Anotaciones'),
                  ])
                    Expanded(
                      child: Semantics(
                        selected: isNotes == notes,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            side: isNotes == notes
                                ? const BorderSide(color: Color(0xFF080C10))
                                : BorderSide.none,
                            backgroundColor: isNotes == notes
                                ? Colors.white
                                : Colors.transparent,
                            foregroundColor: isNotes == notes
                                ? const Color(0xFF080C10)
                                : editorialMuted,
                            minimumSize: const Size(44, 44),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () => widget.onSection(isNotes),
                          child: Text(
                            context.t(label),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (prefs.journalLoadFailed || prefs.actions.loadFailed)
            Text(
              context.t(
                'No pudimos leer todos tus registros. Tus datos se conservan.',
              ),
            ),
          if (notes) ...[
            if (savedNotes.isNotEmpty) ...[
              TextFormField(
                initialValue: query,
                onChanged: (value) => setState(() => query = value),
                decoration: const InputDecoration(
                  hintText: 'Buscar anotaciones',
                  prefixIcon: Icon(Icons.search, color: editorialBlue),
                ),
              ),
              const SizedBox(height: 12),
              if (matches.isEmpty)
                Text(context.t('No encontramos anotaciones con esa búsqueda.')),
              for (final note in matches)
                _row(
                  note.practice,
                  [
                    if (note.feeling != null) note.feeling!,
                    note.note,
                  ].where((s) => s.isNotEmpty).join('\n'),
                  () => note.commitment == null
                      ? editStep(context, prefs, notes: true, existing: note)
                      : _openCommitment(note),
                  trailing: IconButton(
                    tooltip: 'Eliminar nota',
                    onPressed: () => _delete(note),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: editorialMuted,
                    ),
                  ),
                ),
            ] else if (!prefs.journalLoadFailed)
              _empty(
                'notebook-pen',
                'Aún no has guardado anotaciones',
                'Escribe aquí o guarda una frase al terminar una práctica.',
              ),
          ] else ...[
            if (pending.isEmpty && !prefs.journalLoadFailed)
              _empty(
                'list-checks',
                'Aún no tienes pendientes',
                context.t(
                  'Añade algo que quieras hacer. Puede quedar sin fecha',
                ),
              ),
            for (final entry in pending)
              _row(
                entry.commitment?.action ?? entry.note,
                entry.commitment != null
                    ? _date(entry.commitment!.when)
                    : _date(entry.due),
                () => entry.task
                    ? editStep(context, prefs, notes: false, existing: entry)
                    : _openCommitment(entry),
                trailing: entry.task
                    ? IconButton(
                        tooltip: 'Marcar como completada',
                        icon: const Icon(Icons.radio_button_unchecked),
                        onPressed: () => _toggle(entry),
                      )
                    : null,
              ),
            const SizedBox(height: 20),
            const Heading('Historial', size: 21, color: editorialInk),
            TextButton(
              onPressed: () => setState(() => showCompleted = !showCompleted),
              child: Text(
                showCompleted
                    ? 'Ocultar tareas completadas'
                    : 'Tareas completadas',
              ),
            ),
            if (showCompleted) ...[
              if (completed.isEmpty)
                Text(context.t('Aún no tienes tareas completadas.')),
              for (final entry in completed)
                _row(
                  entry.note,
                  'Completada',
                  null,
                  trailing: TextButton(
                    onPressed: () => _toggle(entry),
                    child: Text(context.t('Deshacer')),
                  ),
                ),
            ],
            TextButton(
              onPressed: widget.onProgress,
              child: Text(context.t('Prácticas y acciones')),
            ),
            for (final action in actions)
              _row(
                action.title,
                action.statusLabel,
                () => openAction(context, prefs, action.id),
              ),
          ],
        ],
      ),
    );
  }

  String _date(DateTime? value) => value == null
      ? 'Sin fecha'
      : MaterialLocalizations.of(context).formatMediumDate(value.toLocal());

  void _openCommitment(JournalEntry entry) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CommitmentDetail(entry: entry, preferences: prefs),
    ),
  );

  Future<void> _toggle(JournalEntry entry) async {
    try {
      await prefs.saveEntry(
        JournalEntry(
          id: entry.id,
          practice: entry.practice,
          createdAt: entry.createdAt,
          note: entry.note,
          task: true,
          due: entry.due,
          done: !entry.done,
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.t('No pudimos actualizar tu tarea. Inténtalo de nuevo.'),
            ),
          ),
        );
      }
    }
  }

  Future<void> _delete(JournalEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.t('¿Eliminar esta nota?')),
        content: Text(
          context.t('Esta acción elimina la nota de este dispositivo.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.t('Cancelar')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.t('Eliminar')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await prefs.deleteEntry(entry);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.t('No pudimos eliminar tu nota. Inténtalo de nuevo.'),
            ),
          ),
        );
      }
    }
  }
}

Widget _empty(String icon, String title, String description) => Padding(
  padding: const EdgeInsets.fromLTRB(12, 42, 12, 20),
  child: Column(
    children: [
      _symbol(icon, size: 32),
      const SizedBox(height: 16),
      Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: editorialInk,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        description,
        textAlign: TextAlign.center,
        style: const TextStyle(color: editorialMuted, fontSize: 14),
      ),
    ],
  ),
);

Widget _row(
  String title,
  String detail,
  VoidCallback? onTap, {
  Widget? trailing,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 8),
  child: Material(
    color: surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: editorialLine),
    ),
    child: ListTile(
      onTap: onTap,
      title: Text(
        title,
        style: const TextStyle(
          color: editorialInk,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: detail.isEmpty
          ? null
          : Text(detail, style: const TextStyle(color: editorialMuted)),
      trailing: trailing,
    ),
  ),
);

Future<void> editStep(
  BuildContext context,
  Preferences preferences, {
  required bool notes,
  JournalEntry? existing,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) =>
        _StepEditor(preferences: preferences, notes: notes, existing: existing),
  ),
);

class _StepEditor extends StatefulWidget {
  const _StepEditor({
    required this.preferences,
    required this.notes,
    this.existing,
  });
  final Preferences preferences;
  final bool notes;
  final JournalEntry? existing;

  @override
  State<_StepEditor> createState() => _StepEditorState();
}

class _StepEditorState extends State<_StepEditor> {
  final form = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.existing?.practice);
  late final body = TextEditingController(text: widget.existing?.note);
  late DateTime? due = widget.existing?.due;
  bool saving = false;

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    setState(() => saving = true);
    final old = widget.existing;
    final now = DateTime.now();
    try {
      await widget.preferences.saveEntry(
        JournalEntry(
          id: old?.id ?? '${now.microsecondsSinceEpoch}',
          practice: widget.notes ? title.text.trim() : 'Tarea',
          note: body.text.trim(),
          createdAt: old?.createdAt ?? now,
          feeling: old?.feeling,
          task: !widget.notes,
          due: due,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('No se pudo guardar. Inténtalo de nuevo.')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notes = widget.notes;
    final heading = notes
        ? (widget.existing == null ? 'Nueva anotación' : 'Editar anotación')
        : (widget.existing == null ? 'Añadir tarea' : 'Editar tarea');
    final now = DateUtils.dateOnly(DateTime.now());
    return _StepsTheme(
      child: ScreenFrame(
        color: editorialBackground,
        footer: PrimaryButton(
          notes ? 'Guardar anotación' : 'Guardar tarea',
          onPressed: saving ? null : save,
          busy: saving,
          backgroundColor: editorialPrimary,
        ),
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenHeader(
                label: 'Mis pasos',
                onBack: () => Navigator.pop(context),
              ),
              const SizedBox(height: 20),
              Heading(heading, color: editorialInk),
              const SizedBox(height: 20),
              if (notes) ...[
                TextFormField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Título'),
                  validator: (text) =>
                      text!.trim().isEmpty ? 'Escribe un título.' : null,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: body,
                minLines: notes ? 3 : 1,
                maxLines: notes ? 7 : 3,
                decoration: InputDecoration(
                  labelText: notes ? 'Anotación' : '¿Qué quieres hacer?',
                ),
                validator: (text) => text!.trim().isEmpty
                    ? (notes ? 'Escribe una anotación.' : 'Escribe una tarea.')
                    : null,
              ),
              if (!notes) ...[
                const SizedBox(height: 20),
                Text(context.t('Fecha prevista · Opcional')),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final (label, value) in [
                      ('Hoy', now),
                      ('Mañana', DateTime(now.year, now.month, now.day + 1)),
                      ('Sin fecha', null),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: due == value,
                        onSelected: (_) => setState(() => due = value),
                      ),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: due == null || due!.isBefore(now)
                              ? now
                              : due,
                          firstDate: now,
                          lastDate: DateTime(now.year + 5, now.month, now.day),
                        );
                        if (mounted && picked != null) {
                          setState(() => due = picked);
                        }
                      },
                      child: Text(
                        due == null ||
                                DateUtils.isSameDay(due, now) ||
                                DateUtils.isSameDay(
                                  due,
                                  DateTime(now.year, now.month, now.day + 1),
                                )
                            ? 'Elegir fecha'
                            : MaterialLocalizations.of(context)
                                  .formatMediumDate(due!),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepsTheme extends StatelessWidget {
  const _StepsTheme({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: editorialLine),
    );
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          primary: editorialBlue,
          onSurface: editorialInk,
          onSurfaceVariant: editorialMuted,
          outline: editorialLine,
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: editorialBlue),
        ),
        textTheme: theme.textTheme.copyWith(
          bodyMedium: theme.textTheme.bodyMedium?.copyWith(
            color: editorialMuted,
          ),
          bodyLarge: theme.textTheme.bodyLarge?.copyWith(color: editorialInk),
        ),
        chipTheme: theme.chipTheme.copyWith(
          selectedColor: editorialSelection,
          backgroundColor: surface,
          side: const BorderSide(color: editorialLine),
        ),
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: editorialBlue, width: 2),
          ),
          hintStyle: const TextStyle(color: editorialMuted),
        ),
      ),
      child: child,
    );
  }
}
