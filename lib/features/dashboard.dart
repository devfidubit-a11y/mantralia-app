import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/design.dart';
import '../core/commitment.dart';
import '../core/preferences.dart';
import '../core/real_action.dart';
import '../core/action_store.dart';
import 'actions.dart';
import 'purpose.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.preferences, this.navigationTab});
  final Preferences preferences;
  final ValueNotifier<int>? navigationTab;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _localTab = 0;
  int get tab => widget.navigationTab?.value ?? _localTab;
  set tab(int value) {
    if (widget.navigationTab case final selection?) {
      selection.value = value;
    } else {
      _localTab = value;
    }
  }

  @override
  void initState() {
    super.initState();
    widget.navigationTab?.addListener(_selectTab);
  }

  void _selectTab() => setState(() {});
  String query = '';
  int? collection;
  LocalHistoryEntry? collectionHistory;
  final search = TextEditingController();
  static const tabs = [
    (0, 'Hoy', 'house'),
    (1, 'Explorar', 'compass'),
    (3, 'Mis pasos', 'notebook-pen'),
    (4, 'Tú', 'user'),
  ];
  @override
  void dispose() {
    widget.navigationTab?.removeListener(_selectTab);
    search.dispose();
    super.dispose();
  }

  void picker({bool program = false}) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) =>
          ExperiencePicker(preferences: widget.preferences, program: program),
    ),
  );
  void exercise(ActionExercise exercise) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) =>
          ActionEditor(preferences: widget.preferences, exercise: exercise),
    ),
  );
  int get selectedTab => tab == 2 ? 3 : tab;
  Color get tabHighlight =>
      tab == 0 ? const Color(0xFFDCE9F7) : selectedSurface;
  Color get inactiveTabColor => tab == 0 ? const Color(0xFF57687B) : muted;

  Color get tabForeground => tab == 0 ? const Color(0xFF12406F) : onAccent;

  Widget _icon(String name, Color color, double size) => SvgPicture.asset(
    'assets/icons/$name.svg',
    key: ValueKey(name),
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    excludeFromSemantics: true,
  );

  Widget _iconTile(
    String name,
    Color foreground,
    Color background, {
    required double size,
    required double glyphSize,
  }) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(10),
    ),
    child: _icon(name, foreground, glyphSize),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: tab == 0 ? const Color(0xFFF5F7FA) : null,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  key: ValueKey((tab, collection)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: ListenableBuilder(
                      listenable: widget.preferences,
                      builder: (context, _) => switch (tab) {
                        0 => today(),
                        1 => explore(),
                        2 => ProgressContent(
                          preferences: widget.preferences,
                          onProgram: () => picker(program: true),
                        ),
                        3 => diary(),
                        _ => profile(),
                      },
                    ),
                  ),
                ),
              ),
              Container(
                key: const ValueKey('main-navigation'),
                margin: const EdgeInsets.fromLTRB(24, 6, 24, 26),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: lineColor),
                ),
                child: Row(
                  children: [
                    for (final (id, label, icon) in tabs) ...[
                      if (id != 0) const SizedBox(width: 4),
                      Expanded(
                        child: Semantics(
                          selected: selectedTab == id,
                          child: Tooltip(
                            message: label,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () {
                                collectionHistory?.remove();
                                setState(() => tab = id);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: selectedTab == id
                                      ? tabHighlight
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                constraints: const BoxConstraints(
                                  minHeight: 52,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _icon(
                                      icon,
                                      selectedTab == id
                                          ? tabForeground
                                          : inactiveTabColor,
                                      22,
                                    ),
                                    ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        label,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: selectedTab == id
                                              ? tabForeground
                                              : inactiveTabColor,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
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
  );

  Widget today() {
    final store = widget.preferences.actions;
    final active = store.active;
    final now = localDay(DateTime.now());
    final pending = widget.preferences.journal
        .map((entry) => entry.commitment)
        .whereType<PurposeCommitment>()
        .where((item) => localDay(item.when) == now)
        .firstOrNull;
    void open(String route) => Navigator.pushNamed(context, route);
    const foreground = Color(0xFF0F1F33);
    const secondary = Color(0xFF57687B);
    const blue = Color(0xFF1F5E9E);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        Row(
          children: [
            SvgPicture.asset(
              'assets/brand/mark-light.svg',
              width: 25,
              height: 25,
              excludeFromSemantics: true,
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                'mantralia',
                style: TextStyle(
                  color: foreground,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Heading(
          active == null ? 'Tu meditación de hoy' : 'Continúa tu práctica',
          size: 36,
          color: foreground,
        ),
        const SizedBox(height: 14),
        if (store.loadFailed)
          const Text(
            'No pudimos leer tu recorrido. Los datos se conservan.',
            style: TextStyle(color: secondary),
          ),
        if (active == null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFD5DDE7)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/images/today-presente.webp',
                    height: 158,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Row(
                      children: [
                        const Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '5 min · Cuerpo',
                                style: TextStyle(
                                  color: secondary,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Notar el apoyo del cuerpo',
                                style: TextStyle(
                                  color: foreground,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 2,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF193B3A),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 48),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                              ),
                              onPressed: () => open('/welcome/body'),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Flexible(
                                    child: Text(
                                      'Empezar',
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _icon('arrow-right', Colors.white, 16),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${active.title} · ${active.statusLabel}',
                style: const TextStyle(color: secondary),
              ),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF080C10),
                  foregroundColor: Colors.white,
                ),
                onPressed: () =>
                    openAction(context, widget.preferences, active.id),
                child: const Text('Continuar'),
              ),
            ],
          ),
        const SizedBox(height: 10),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: foreground,
            minimumSize: const Size(0, 48),
            side: const BorderSide(color: Color(0xFFD5DDE7)),
          ),
          onPressed: () => open('/mood'),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  active == null ? 'Ayúdame a elegir' : 'Elegir otra',
                ),
              ),
              const SizedBox(width: 8),
              _icon('list-filter', blue, 20),
            ],
          ),
        ),
        if (active != null &&
            [
              ActionStatus.inProgress,
              ActionStatus.partial,
            ].contains(active.status) &&
            !store.dismissedCheckIns.contains(active.id)) ...[
          const SizedBox(height: 18),
          LumaCard(
            light: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Heading(
                  '¿Cómo te fue con tu paso?',
                  size: 22,
                  color: onAccent,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Hacerlo, avanzar una parte o ajustarlo. Puedes registrarlo cuando quieras.',
                  style: TextStyle(color: Color(0xFF4F5E43), fontSize: 14),
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  'Reconocer mi avance',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ActionReport(
                        preferences: widget.preferences,
                        id: active.id,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      setState(() => store.dismissCheckIn(active.id)),
                  style: TextButton.styleFrom(foregroundColor: onAccent),
                  child: const Text('Ahora no'),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        const Heading('Cultiva tu intención', size: 22, color: foreground),
        const SizedBox(height: 4),
        _link(
          'Escribir mi petición',
          'Peticiones al universo',
          'notebook-pen',
          () => open('/welcome/petition'),
        ),
        _link(
          'Visualizar mi intención',
          'Manifestación guiada',
          'sparkles',
          () => open('/welcome/manifestation'),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD5DDE7)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Para hoy',
                      style: TextStyle(color: blue, fontSize: 13),
                    ),
                    Text(
                      widget.preferences.journalLoadFailed
                          ? 'No pudimos leer tus pendientes.'
                          : pending?.action ?? 'Sin tareas para hoy',
                      style: const TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: blue,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(44, 44),
                      ),
                      onPressed: () => setState(() => tab = 3),
                      child: const Text(
                        'Ver pendientes',
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 84,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: foreground,
                    backgroundColor: const Color(0xFFEAF1F8),
                    minimumSize: const Size(76, 56),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => open('/welcome/petition'),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _icon('notebook-pen', blue, 20),
                      const SizedBox(height: 3),
                      const Text('Anotar', textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Expanded(
              child: Heading(
                'Más formas de practicar',
                size: 18,
                color: foreground,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => tab = 1),
              child: const Text(
                'Ver todas',
                style: TextStyle(color: blue, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, box) {
            final columns =
                box.maxWidth < 320 ||
                    MediaQuery.textScalerOf(context).scale(13) > 16
                ? 2
                : 4;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, route, icon, color, tint) in const [
                  (
                    'Meditar',
                    '/meditations',
                    'flower-2',
                    blue,
                    Color(0xFFE6EFFA),
                  ),
                  (
                    'Escribir',
                    '/welcome/petition',
                    'notebook-pen',
                    Color(0xFF5B4FA8),
                    Color(0xFFF0ECFA),
                  ),
                  (
                    'Actuar',
                    '/actions',
                    'list-checks',
                    blue,
                    Color(0xFFE6EFFA),
                  ),
                  (
                    'Rituales',
                    '/purpose',
                    'sparkles',
                    Color(0xFF96650F),
                    Color(0xFFFAEFDB),
                  ),
                ])
                  SizedBox(
                    width: (box.maxWidth - 8 * (columns - 1)) / columns,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: surface,
                        foregroundColor: foreground,
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: Color(0xFFD5DDE7)),
                      ),
                      onPressed: () => open(route),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _iconTile(icon, color, tint, size: 28, glyphSize: 20),
                          const SizedBox(height: 3),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  static const categories = [
    (
      'Meditación',
      'Elige una guía para volver al presente.',
      'meditation',
      '/meditations',
      'calma cuerpo respiración',
    ),
    (
      'Manifestación',
      'Visualiza tu intención',
      'manifestation',
      '/welcome/manifestation',
      'visualización intención',
    ),
    (
      'Peticiones al universo',
      'Escribe lo que deseas',
      'petition',
      '/welcome/petition',
      'escribir intención',
    ),
    ('Prosperidad', 'Cultiva un proyecto', 'prosperity', '', 'proyecto acción'),
    (
      'Abundancia',
      'Reconoce lo que valoras',
      'abundance',
      '',
      'gratitud reflexión',
    ),
  ];

  void openCategory(int index) {
    final route = categories[index].$4;
    if (route.isNotEmpty) {
      Navigator.pushNamed(context, route);
      return;
    }
    final entry = LocalHistoryEntry(
      onRemove: () {
        collectionHistory = null;
        if (mounted) setState(() => collection = null);
      },
    );
    collectionHistory = entry;
    ModalRoute.of(context)?.addLocalHistoryEntry(entry);
    setState(() => collection = index);
  }

  Widget _exploreImage(String name) => Image.asset(
    'assets/explore/$name.webp',
    fit: BoxFit.cover,
    excludeFromSemantics: true,
  );

  Widget _categoryCard(int index) {
    final (title, subtitle, image, _, _) = categories[index];
    final copy = Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Heading(title, size: index == 0 ? 23 : 17),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 13)),
          if (index == 0) ...[
            const SizedBox(height: 6),
            const Text(
              'Ver meditaciones →',
              style: TextStyle(
                color: accent,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
    return Material(
      color: index == 0 ? paper : surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openCategory(index),
        child: index == 0
            ? Row(
                children: [
                  Expanded(child: copy),
                  SizedBox(
                    width: 110,
                    height: 134,
                    child: _exploreImage(image),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(aspectRatio: 2.05, child: _exploreImage(image)),
                  copy,
                ],
              ),
      ),
    );
  }

  Widget explore() {
    if (collection case final index?) return _collection(index);
    final term = query.trim().toLowerCase();
    final results = [
      for (var i = 0; i < categories.length; i++)
        if (term.isEmpty ||
            '${categories[i].$1} ${categories[i].$2} ${categories[i].$5}'
                .toLowerCase()
                .contains(term))
          i,
    ];
    void clear() => setState(() {
      search.clear();
      query = '';
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        const Heading('Explorar'),
        const SizedBox(height: 14),
        TextField(
          controller: search,
          onChanged: (value) => setState(() => query = value),
          decoration: InputDecoration(
            hintText: 'Buscar práctica o tema',
            fillColor: raisedSurface,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Borrar búsqueda',
                    onPressed: clear,
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 14),
        if (results.contains(0)) _categoryCard(0),
        if (term.isEmpty) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.pushNamed(context, '/mood'),
            child: const Text('Ayúdame a elegir'),
          ),
        ],
        const SizedBox(height: 12),
        if (results.isEmpty) ...[
          const Text('No encontramos esa práctica.'),
          SecondaryButton('Ver todo', onPressed: clear),
        ],
        LayoutBuilder(
          builder: (context, box) => Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final index in results.where((i) => i != 0))
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(17) > 25
                      ? box.maxWidth
                      : (box.maxWidth - 12) / 2,
                  child: _categoryCard(index),
                ),
            ],
          ),
        ),
        if (term.isEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pushNamed(context, '/meditations'),
                child: const Text('Todas las guías'),
              ),
              const Tooltip(
                message: 'Todavía no disponible',
                child: OutlinedButton(
                  onPressed: null,
                  child: Text('Profesionales'),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _collection(int index) {
    final prosperity = index == 3;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Volver a Explorar',
              onPressed: () => collectionHistory?.remove(),
              icon: const Icon(Icons.arrow_back),
            ),
            const Text('EXPLORAR'),
          ],
        ),
        const SizedBox(height: 12),
        Heading(categories[index].$1),
        Text(
          prosperity
              ? 'Dale forma a un proyecto que te importa.'
              : 'Reconoce qué te sostiene en la vida cotidiana.',
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 180,
                child: _exploreImage(
                  prosperity ? 'prosperity-cover' : 'abundance-cover',
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Heading(
                      prosperity ? 'Tu próximo paso' : 'Tres cosas que valoras',
                      size: 24,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      prosperity
                          ? 'Elige una tarea pequeña que acerque tu proyecto a lo que deseas.'
                          : 'Trae a la memoria un gesto, una persona o algo cotidiano que apreciaste hoy.',
                    ),
                    if (prosperity)
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/actions'),
                        child: const Text('Explorar acciones →'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget diary() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const ScreenHeader(label: 'MI DIARIO'),
      const SizedBox(height: 24),
      const Heading('Aquí queda\nlo que importa.'),
      const SizedBox(height: 12),
      const Text('Tus reflexiones y pequeños pasos, solo para ti.'),
      const SizedBox(height: 24),
      if (widget.preferences.journalLoadFailed ||
          widget.preferences.actions.loadFailed)
        const LumaCard(
          child: Text(
            'No pudimos leer todos tus registros. Se conservan para reintentar cuando vuelvas a abrir la app.',
          ),
        ),
      if (widget.preferences.actions.items.isEmpty &&
          widget.preferences.journal.isEmpty) ...[
        const LumaCard(
          light: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Heading(
                'Tu historia empieza\ncon una experiencia.',
                size: 27,
                color: onAccent,
              ),
              SizedBox(height: 14),
              Text(
                'Los compromisos guardados, los pasos realizados y tus notas aparecerán aquí.',
                style: TextStyle(color: Color(0xFF4F5E43)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton('Elegir un paso pequeño', onPressed: () => picker()),
      ],
      for (final item in widget.preferences.actions.items)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _historyCard(
            item.title,
            '${item.statusLabel} · Registrada por ti',
            item.action,
            () => openAction(context, widget.preferences, item.id),
          ),
        ),
      for (final entry in widget.preferences.journal)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _historyCard(
            entry.practice,
            MaterialLocalizations.of(context).formatMediumDate(entry.createdAt),
            entry.commitment?.action ??
                [
                  if (entry.feeling != null) entry.feeling!,
                  if (entry.note.isNotEmpty) entry.note,
                ].join('\n'),
            entry.commitment == null
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => CommitmentDetail(
                        entry: entry,
                        preferences: widget.preferences,
                      ),
                    ),
                  ),
            trailing: IconButton(
              tooltip: 'Eliminar nota',
              onPressed: () => deleteEntry(entry),
              icon: const Icon(Icons.delete_outline_rounded, color: muted),
            ),
          ),
        ),
      const SizedBox(height: 18),
      const Text(
        'Guardado en este dispositivo. Los compromisos elegidos no cuentan como acciones realizadas.',
        style: TextStyle(fontSize: 13),
      ),
    ],
  );

  Widget _historyCard(
    String title,
    String status,
    String description,
    VoidCallback? onTap, {
    Widget? trailing,
  }) => Material(
    color: surface,
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    status,
                    style: const TextStyle(fontSize: 11, color: accent),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(description, style: const TextStyle(fontSize: 14)),
            ],
          ],
        ),
      ),
    ),
  );

  Future<void> deleteEntry(JournalEntry entry) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar esta nota?'),
        content: const Text('Esta acción elimina la nota de este dispositivo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await widget.preferences.deleteEntry(entry);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No pudimos eliminar tu nota. Inténtalo de nuevo.'),
          ),
        );
      }
    }
  }

  Widget profile() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const ScreenHeader(label: 'TU ESPACIO'),
      const SizedBox(height: 24),
      const Heading('A tu manera.\nA tu ritmo.'),
      const SizedBox(height: 12),
      const Text(
        'Un espacio para tus prácticas, tus decisiones y lo que quieres recordar.',
      ),
      const SizedBox(height: 24),
      const LumaCard(
        light: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.person_outline_rounded, color: onAccent, size: 34),
            SizedBox(height: 14),
            Heading('Tu espacio personal', size: 25, color: onAccent),
            SizedBox(height: 10),
            Text(
              'Estás explorando sin cuenta. Tus datos se guardan en este dispositivo.',
              style: TextStyle(color: Color(0xFF4F5E43)),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      _link(
        'Mi plan',
        widget.preferences.intention ?? 'Intención, energía y temas',
        Icons.tune_rounded,
        () => Navigator.pushNamed(context, '/plan'),
      ),
      _link(
        'Mi diario',
        'Tus notas y pasos registrados',
        Icons.menu_book_outlined,
        () => setState(() => tab = 3),
      ),
      _link(
        'Mi progreso',
        'Prácticas y pasos por separado',
        Icons.bar_chart_rounded,
        () => setState(() => tab = 2),
      ),
      _link(
        'Iniciar sesión',
        'Acceso por cuenta aún pendiente de conexión',
        Icons.person_outline_rounded,
        () => Navigator.pushNamed(context, '/login'),
      ),
    ],
  );

  Widget _link(
    String title,
    String subtitle,
    Object icon,
    VoidCallback onTap,
  ) => Container(
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: lineColor)),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: icon is String ? 11 : 18),
        child: Row(
          children: [
            if (icon is String)
              _iconTile(
                icon,
                icon == 'notebook-pen'
                    ? const Color(0xFF5B4FA8)
                    : const Color(0xFF914626),
                icon == 'notebook-pen'
                    ? const Color(0xFFE1DEF6)
                    : const Color(0xFFF8DDD0),
                size: 38,
                glyphSize: 24,
              )
            else
              Icon(icon as IconData, color: accent, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(subtitle, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (icon is String)
              _icon('arrow-up-right', const Color(0xFF1F5E9E), 18)
            else
              const Icon(Icons.north_east_rounded, color: muted, size: 18),
          ],
        ),
      ),
    ),
  );
}

class ProgressContent extends StatelessWidget {
  const ProgressContent({
    super.key,
    required this.preferences,
    required this.onProgram,
  });
  final Preferences preferences;
  final VoidCallback onProgram;
  @override
  Widget build(BuildContext context) {
    final store = preferences.actions;
    final now = DateTime.now();
    final days = store.practiceDaysThisWeek(now);
    final actions = store.completedThisWeek(now);
    final monday = DateUtilsLocal.monday(now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(label: 'MI PROGRESO'),
        const SizedBox(height: 24),
        const Heading('Tu recorrido,\na tu ritmo.'),
        const SizedBox(height: 12),
        const Text('Lo que practicas y lo que haces tienen su propio espacio.'),
        const SizedBox(height: 24),
        if (store.loadFailed)
          const LumaCard(
            child: Text(
              'No pudimos leer tu recorrido. Tus datos se conservan. Vuelve a abrir la app para reintentar.',
            ),
          )
        else ...[
          LumaCard(
            light: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'ESTA SEMANA',
                  style: TextStyle(
                    color: Color(0xFF4F5E43),
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 18),
                Heading('${days.length}', size: 48, color: onAccent),
                Text(
                  days.length == 1
                      ? 'día de práctica guiada'
                      : 'días de práctica guiada',
                  style: TextStyle(color: onAccent),
                ),
                const SizedBox(height: 18),
                Heading('${actions.length}', size: 48, color: onAccent),
                Text(
                  actions.length == 1
                      ? 'paso cotidiano realizado'
                      : 'pasos cotidianos realizados',
                  style: TextStyle(color: onAccent),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Registros declarados por ti. No representan una puntuación de bienestar.',
                  style: TextStyle(color: Color(0xFF4F5E43), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Semantics(
                    label:
                        '${MaterialLocalizations.of(context).formatMediumDate(monday.add(Duration(days: i)))}: ${days.contains(localDay(monday.add(Duration(days: i)))) ? 'práctica registrada' : 'sin práctica registrada'}',
                    child: Column(
                      children: [
                        Text(
                          const ['L', 'M', 'X', 'J', 'V', 'S', 'D'][i],
                          style: const TextStyle(fontSize: 11, color: muted),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                days.contains(
                                  localDay(monday.add(Duration(days: i))),
                                )
                                ? accent
                                : surface,
                            border: Border.all(color: lineColor),
                          ),
                          child:
                              days.contains(
                                localDay(monday.add(Duration(days: i))),
                              )
                              ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: onAccent,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            '${store.items.where((a) => a.status == ActionStatus.partial).length} pasos con avance parcial conservado',
            style: const TextStyle(fontSize: 14),
          ),
        ],
        const SizedBox(height: 28),
        const Heading('Volver también\nes continuar.', size: 26),
        const SizedBox(height: 12),
        const Text(
          'Tu historial permanece después de una pausa. Descansar, pedir apoyo y aprender también tienen un lugar aquí.',
        ),
        const SizedBox(height: 22),
        PrimaryButton('Explorar las siete experiencias', onPressed: onProgram),
      ],
    );
  }
}
