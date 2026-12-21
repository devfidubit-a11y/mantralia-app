import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/preferences.dart';
import 'shell.dart';
import 'ritual_page.dart';

class _PageTitle extends StatelessWidget {
  const _PageTitle(this.text, {this.size = 28, this.align = TextAlign.start});
  final String text;
  final double size;
  final TextAlign align;
  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    style: TextStyle(
      color: M3.ink,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.08,
      letterSpacing: -0.6,
    ),
  );
}

class _BodyText extends StatelessWidget {
  const _BodyText(this.text, {this.size = 15, this.align = TextAlign.start, this.color = M3.body});
  final String text;
  final double size;
  final TextAlign align;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    style: TextStyle(color: color, fontSize: size, fontWeight: FontWeight.w500, height: 1.35),
  );
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label, this.icon = 'star'});
  final String label;
  final String icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: M3.accentSoft,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: M3.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Glyph(icon, size: 15, color: M3.accent),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(color: M3.ink, fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _StageTile extends StatelessWidget {
  const _StageTile({required this.badge, required this.title, this.detail, this.active = false, this.onTap});
  final String badge;
  final String title;
  final String? detail;
  final bool active;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active ? M3.accentSoft : M3.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: active ? M3.accent : M3.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? M3.accentSoft : M3.surfaceElevated,
                shape: BoxShape.circle,
                border: Border.all(color: M3.border),
              ),
              child: Text(
                badge,
                style: const TextStyle(color: M3.ink, fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: M3.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  if (detail != null) ...[const SizedBox(height: 4), _BodyText(detail!, size: 14)],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SelectTile extends StatelessWidget {
  const _SelectTile({required this.title, required this.selected, required this.onTap});
  final String title;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? M3.accentSoft : M3.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? M3.accent : M3.border),
        ),
        child: Row(
          children: [
            IconBadge(
              icon: selected ? 'check_circle' : 'radio_button_unchecked',
              color: selected ? M3.accent : M3.muted,
              background: M3.surface,
              size: 30,
              radius: 15,
              iconSize: 17,
              border: M3.border,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: M3.ink, fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _NoteText extends StatelessWidget {
  const _NoteText(this.text, {this.align = TextAlign.center});
  final String text;
  final TextAlign align;
  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    style: const TextStyle(color: M3.muted, fontSize: 13, fontWeight: FontWeight.w500, height: 1.35),
  );
}

class _SecondaryTextAction extends StatelessWidget {
  const _SecondaryTextAction({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: M3.ink,
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      child: Text(label, textAlign: TextAlign.center),
    ),
  );
}

List<Map<String, dynamic>> _entries(Preferences preferences, bool tarot) {
  final data = preferences.journey[tarot ? 'tarot_entries' : 'codes_entries'];
  if (data is! List) return [];
  return data.whereType<Map<String, dynamic>>().where((item) => item['summary'] is String).toList();
}

class SymbolHub extends StatelessWidget {
  const SymbolHub({super.key, required this.preferences, required this.tarot});
  final Preferences preferences;
  final bool tarot;

  Widget _practiceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) => Material(
    color: M3.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: M3.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: tarot ? 76 : 90),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: M3.accent, size: 36),
            SizedBox(width: tarot ? 12 : 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 5,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: M3.ink, fontSize: 17, height: 1.3, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: M3.ink, fontSize: tarot ? 14 : 13, height: 1.3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    void begin([String? question]) =>
        Navigator.pushNamed(context, tarot ? '/tarot/question' : '/codes/setup', arguments: question);
    return RitualPage(
      header: tarot ? 'Reflexión simbólica' : 'Repetición con intención',
      image: tarot ? 'tarot' : 'codes',
      imageHeight: tarot ? 290 : 300,
      action: PrimaryAction(label: tarot ? 'Comenzar mi lectura' : 'Elegir mi intención', onPressed: begin),
      tabs: TabBarM3(
        index: 1,
        onSelect: (i) {
          final route = const ['/home', '/practices', '/signals', '/profile'][i];
          Navigator.pushNamedAndRemoveUntil(context, route, (route) => false);
        },
        onQuick: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: M3.surface,
          builder: (_) => QuickSheet(preferences: preferences),
        ),
      ),
      children: [
        _PageTitle(
          tarot ? 'Revisa una pregunta\ncon una carta simbólica.' : 'Repite un código.\nConcéntrate en tu deseo.',
          size: tarot ? 32 : 28,
        ),
        _BodyText(
          tarot
              ? 'Una carta simbólica puede ayudarte a ordenar lo que hoy te preocupa.'
              : 'Dedica unos minutos a repetir una secuencia y recordar lo que quieres.',
          size: tarot ? 16 : 15,
          color: M3.ink,
        ),
        if (tarot)
          const ColoredBox(
            color: M3.surface,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    'LECTURA CONTEMPLATIVA',
                    style: TextStyle(color: M3.body, fontWeight: FontWeight.w600, fontSize: 12, height: 1.28),
                  ),
                  Text(
                    'Una carta, una pregunta.',
                    style: TextStyle(color: M3.ink, fontWeight: FontWeight.w600, fontSize: 23, height: 1.28),
                  ),
                  Text(
                    '5 min · Una carta y tu reflexión',
                    style: TextStyle(color: M3.ink, fontSize: 14, height: 1.28),
                  ),
                ],
              ),
            ),
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: const Center(
              child: Text('6 min · Voz y contador', style: TextStyle(color: M3.ink, fontSize: 14, height: 1.35)),
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tarot ? 6 : 10,
          children: [
            const Text(
              'Sigue explorando',
              style: TextStyle(color: M3.ink, fontSize: 20, height: 1.25, fontWeight: FontWeight.w600),
            ),
            _practiceCard(
              icon: tarot ? Icons.signpost_outlined : Icons.timer_outlined,
              title: tarot ? 'Mirar una decisión' : 'Contar repeticiones',
              subtitle: tarot ? '8 min · Explorar posibilidades' : '5 min · Repetición guiada',
              onTap: () => begin(tarot ? _questions.last : null),
            ),
            _practiceCard(
              icon: tarot ? Icons.bedtime_outlined : Icons.edit_note_outlined,
              title: tarot ? 'Cerrar el día' : 'Anotar una reflexión',
              subtitle: tarot ? '6 min · Pregunta y diario' : '7 min · Reflexión y registro',
              onTap: () {
                if (tarot) {
                  begin(_questions[1]);
                } else {
                  Navigator.pushNamed(context, '/codes/integrate');
                }
              },
            ),
          ],
        ),
        ListenableBuilder(
          listenable: preferences,
          builder: (context, _) {
            final entries = _entries(preferences, tarot);
            if (entries.isEmpty) return const SizedBox.shrink();
            return _SecondaryTextAction(
              label: 'Mi diario',
              onTap: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => SafeArea(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final entry in entries.reversed)
                        ListTile(
                          title: Text(entry['summary'] as String),
                          subtitle: entry['note'] == null ? null : Text(entry['note'] as String),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

Future<T?> _choose<T>(BuildContext context, List<T> options, T selected, String Function(T) label) =>
    showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final option in options)
              ListTile(
                title: Text(label(option)),
                trailing: option == selected ? const Icon(Icons.check, color: M3.accent) : null,
                onTap: () => Navigator.pop(context, option),
              ),
          ],
        ),
      ),
    );

const _questions = [
  '¿Qué necesito atender en este momento?',
  '¿Qué me llevo de este día?',
  '¿Qué decisión pide claridad?',
];

class TarotQuestionScreen extends StatefulWidget {
  const TarotQuestionScreen({super.key, this.question});
  final String? question;
  @override
  State<TarotQuestionScreen> createState() => _TarotQuestionScreenState();
}

class _TarotQuestionScreenState extends State<TarotQuestionScreen> {
  late String question = widget.question ?? _questions.first;
  Future<void> _change() async {
    final next = await _choose(context, _questions, question, (v) => v);
    if (mounted && next != null) setState(() => question = next);
  }

  @override
  Widget build(BuildContext context) {
    void reveal() => Navigator.pushNamed(context, '/tarot/card', arguments: question);
    return RitualPage(
      header: 'Reflexión · una carta',
      action: PrimaryAction(label: 'Descubrir mi carta · 5 min', onPressed: reveal),
      secondary: _SecondaryTextAction(label: 'Cambiar mi pregunta', onTap: _change),
      children: [
        Row(
          children: [
            const Expanded(child: _PageTitle('Una pregunta\nsobre tu situación.', size: 32)),
            const SizedBox(width: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset('assets/m3/tarot_thumb.webp', width: 86, height: 64, fit: BoxFit.cover),
            ),
          ],
        ),
        const _BodyText('Elige una pregunta sobre lo que puedes observar o decidir.'),
        const Align(
          alignment: Alignment.centerLeft,
          child: _MetaPill(label: '2 pasos · A tu ritmo'),
        ),
        _StageTile(badge: '1', title: 'Mi pregunta', detail: question, active: true, onTap: _change),
        _StageTile(badge: '2', title: 'Una carta para reflexionar', onTap: reveal),
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: AspectRatio(
            aspectRatio: 382 / 258,
            child: Image.asset('assets/m3/tarot_question.webp', fit: BoxFit.cover),
          ),
        ),
      ],
    );
  }
}

class TarotCardScreen extends StatelessWidget {
  const TarotCardScreen({super.key, this.question});
  final String? question;
  @override
  Widget build(BuildContext context) => RitualPage(
    header: 'Mi carta · reflexión',
    image: 'tarot_card',
    imageHeight: 420,
    action: PrimaryAction(
      label: 'Escribir mi reflexión',
      onPressed: () => Navigator.pushNamed(context, '/tarot/reflect', arguments: question ?? _questions.first),
    ),
    secondary: _SecondaryTextAction(label: 'Volver a mi pregunta', onTap: () => Navigator.maybePop(context)),
    children: [
      const _PageTitle('Una carta simbólica: revisa una decisión.', size: 30),
      const _BodyText('Observa qué te sugiere esta imagen.'),
      Panel(
        padding: const EdgeInsets.all(14),
        children: [
          const _BodyText('Una lectura simbólica para hoy', size: 14, color: M3.accent),
          const SizedBox(height: 6),
          _BodyText(question ?? _questions.first),
        ],
      ),
      const _PageTitle('Escribe qué necesitas saber antes de decidir.', size: 24),
      const _BodyText('Puedes tomar una idea, cuestionarla o dejarla pasar.'),
    ],
  );
}

typedef CodeSession = ({String code, String intention, int target});
const _defaultSession = (code: '888', intention: 'reconocer mis recursos.', target: 45);
const _sequences = ['000', '111', '222', '333', '444', '555', '666', '777', '888', '369'];

class CodesSetupScreen extends StatefulWidget {
  const CodesSetupScreen({super.key, this.code});
  final String? code;
  @override
  State<CodesSetupScreen> createState() => _CodesSetupScreenState();
}

class _CodesSetupScreenState extends State<CodesSetupScreen> {
  late String code = _sequences.contains(widget.code) ? widget.code! : _defaultSession.code;
  int count = _defaultSession.target;
  String intention = _defaultSession.intention;
  Future<void> _editSequence() async {
    final value = await _choose(context, _sequences, code, (v) => v);
    if (mounted && value != null) setState(() => code = value);
  }

  Future<void> _editIntention() async {
    var draft = intention;
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Mi intención'),
        content: TextFormField(
          initialValue: draft,
          maxLength: 160,
          maxLines: 3,
          onChanged: (text) => draft = text,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, draft.trim()), child: const Text('Aplicar')),
        ],
      ),
    );
    if (mounted && value != null && value.isNotEmpty) setState(() => intention = value);
  }

  @override
  Widget build(BuildContext context) => RitualPage(
    header: 'Repetición simbólica',
    action: PrimaryAction(
      label: 'Comenzar · $count repeticiones',
      onPressed: () => Navigator.pushNamed(
        context,
        '/codes/count',
        arguments: (code: code, intention: intention, target: count),
      ),
    ),
    secondary: _SecondaryTextAction(label: 'Editar secuencia', onTap: _editSequence),
    children: [
      const _PageTitle('Elige cómo contar\ntus repeticiones.', size: 32),
      const _BodyText('Elige cuántas veces quieres repetir el código.'),
      const Align(
        alignment: Alignment.centerLeft,
        child: _MetaPill(label: '4 pasos · A tu ritmo', icon: 'tag'),
      ),
      _StageTile(badge: '1', title: 'Mi intención', detail: intention, active: true, onTap: _editIntention),
      _StageTile(badge: '2', title: 'La secuencia que elijo', detail: code, onTap: _editSequence),
      _StageTile(
        badge: '3',
        title: '$count repeticiones',
        onTap: () async {
          final next = await _choose(context, const [9, 27, 45, 108], count, (n) => '$n repeticiones');
          if (mounted && next != null) setState(() => count = next);
        },
      ),
      const _StageTile(badge: '4', title: 'Contador manual'),
    ],
  );
}

class CodesCountScreen extends StatefulWidget {
  const CodesCountScreen({super.key, this.session});
  final CodeSession? session;
  @override
  State<CodesCountScreen> createState() => _CodesCountScreenState();
}

class _CodesCountScreenState extends State<CodesCountScreen> {
  int done = 0;
  @override
  Widget build(BuildContext context) {
    final (:code, :target, :intention) = widget.session ?? _defaultSession;
    return RitualPage(
      header: 'RITUAL SIMBÓLICO · $code',
      close: true,
      action: PrimaryAction(
        label: 'Elegir mi próximo paso',
        onPressed: () =>
            Navigator.pushNamed(context, '/codes/integrate', arguments: '$code · $done de $target · $intention'),
      ),
      secondary: const _NoteText('Una práctica de intención, sin resultados garantizados.'),
      children: [
        const _PageTitle('Cuenta tus repeticiones', align: TextAlign.center),
        _BodyText(
          'Repite «$code» en voz baja o mentalmente.\nToca el círculo después de cada repetición.',
          align: TextAlign.center,
          size: 16,
        ),
        _PageTitle(code, size: 44, align: TextAlign.center),
        _BodyText('Tu intención: $intention', align: TextAlign.center, size: 16),
        Center(
          child: Semantics(
            button: true,
            label: 'Sumar repetición',
            value: '$done de $target',
            enabled: done < target,
            child: Material(
              color: M3.accentSoft,
              shape: const CircleBorder(side: BorderSide(color: M3.accent, width: 1.5)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: done < target ? () => setState(() => done++) : null,
                child: SizedBox.square(
                  dimension: 246,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _PageTitle('$done', size: 88),
                          const SizedBox(height: 14),
                          Text(
                            'DE $target REPETICIONES',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              letterSpacing: 1.1,
                              color: M3.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        LinearProgressIndicator(
          value: done / target,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
          color: M3.accent,
          backgroundColor: M3.surfaceElevated,
        ),
        _NoteText('$done de $target · Puedes cerrar cuando quieras.'),
        TextButton(
          style: TextButton.styleFrom(
            backgroundColor: M3.surface,
            disabledForegroundColor: M3.muted,
            foregroundColor: M3.ink,
            minimumSize: const Size.fromHeight(44),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: done == 0 ? null : () => setState(() => done--),
          child: const Text('Deshacer repetición'),
        ),
      ],
    );
  }
}

class SymbolJournal extends StatefulWidget {
  const SymbolJournal({super.key, required this.preferences, required this.tarot, this.summary});
  final Preferences preferences;
  final bool tarot;
  final String? summary;
  @override
  State<SymbolJournal> createState() => _SymbolJournalState();
}

class _SymbolJournalState extends State<SymbolJournal> {
  final idea = TextEditingController();
  bool withIdea = true;
  bool saving = false;
  @override
  void dispose() {
    idea.dispose();
    super.dispose();
  }

  void _finish() {
    final prefix = widget.tarot ? '/tarot/' : '/codes/';
    Navigator.popUntil(context, (r) => r.isFirst || !(r.settings.name ?? '').startsWith(prefix));
  }

  Future<void> _save() async {
    if (saving) return;
    setState(() => saving = true);
    final tarot = widget.tarot;
    final key = tarot ? 'tarot_entries' : 'codes_entries';
    try {
      await widget.preferences.saveJourney({
        key: [
          ..._entries(widget.preferences, tarot),
          {
            'summary': widget.summary ?? (tarot ? _questions.first : 'Reflexión sobre mi deseo'),
            if (withIdea && idea.text.trim().isNotEmpty) 'note': idea.text.trim(),
            'date': DateTime.now().toIso8601String(),
          },
        ],
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No se pudo guardar la reflexión. Inténtalo de nuevo.')));
      return;
    }
    if (mounted && ModalRoute.of(context)!.isCurrent) _finish();
  }

  @override
  Widget build(BuildContext context) {
    final tarot = widget.tarot;
    return RitualPage(
      header: tarot ? 'Reflexión · mi diario' : 'Después de tu ritual',
      action: PrimaryAction(label: 'Guardar en mi diario', onPressed: saving ? null : _save),
      secondary: _SecondaryTextAction(label: 'Terminar sin registrar', onTap: saving ? null : _finish),
      children: [
        _PageTitle(tarot ? '¿Qué idea\nquieres anotar?' : 'Del ritual\na tu siguiente paso.', size: 32),
        const _BodyText('Una palabra, una nota o simplemente continuar. El registro es opcional.'),
        _SelectTile(
          title: tarot ? 'Encontré una idea' : 'Quiero anotar una idea',
          selected: withIdea,
          onTap: () => setState(() => withIdea = true),
        ),
        _SelectTile(
          title: tarot ? 'No encontré una idea' : 'Sin una idea que anotar',
          selected: !withIdea,
          onTap: () => setState(() => withIdea = false),
        ),
        if (withIdea)
          TextFieldM3(
            controller: idea,
            label: tarot ? '¿Qué idea quiero anotar?' : '¿Qué puedo hacer hoy por este deseo?',
            hint: 'Una idea que quieras recordar…',
          ),
        const _NoteText('El registro es privado. Puedes omitir la nota.', align: TextAlign.start),
        Material(
          color: M3.surface,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: M3.border),
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            title: Text(
              tarot ? 'Reconocer una capacidad' : 'Reconocer una aportación',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            subtitle: const Text('3 min · Guía paso a paso'),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              _BodyText(
                tarot
                    ? '1. Recuerda una situación difícil que resolviste.\n2. Nombra la capacidad que usaste.\n3. Elige cómo aplicarla hoy.'
                    : '1. Recuerda un gesto que ayudó a alguien.\n2. Identifica qué aportaste.\n3. Elige un gesto que puedas repetir hoy.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
