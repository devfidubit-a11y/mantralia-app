import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/design.dart';
import '../core/preferences.dart';
import '../core/real_action.dart';
import '../core/action_store.dart';
import 'actions.dart';
import 'steps.dart';
import '../l10n/app_text.dart';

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
  int get selectedTab => tab == 2 || tab == 5 ? 3 : tab;
  bool get _usesEditorialPalette => tab != 2;
  Color get tabHighlight =>
      _usesEditorialPalette ? Colors.white : selectedSurface;
  Color get inactiveTabColor => _usesEditorialPalette ? editorialMuted : muted;
  Color get tabForeground => _usesEditorialPalette ? inkButton : onAccent;
  Color get tabRing => _usesEditorialPalette ? inkButton : Colors.transparent;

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
    backgroundColor: _usesEditorialPalette ? editorialBackground : null,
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
                        3 || 5 => StepsContent(
                          preferences: widget.preferences,
                          notes: tab == 5,
                          onSection: (notes) =>
                              setState(() => tab = notes ? 5 : 3),
                          onHome: () => setState(() => tab = 0),
                          onProgress: () => setState(() => tab = 2),
                        ),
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
                  border: Border.all(
                    color: _usesEditorialPalette ? editorialLine : lineColor,
                  ),
                ),
                child: Row(
                  children: [
                    for (final (id, label, icon) in tabs) ...[
                      if (id != 0) const SizedBox(width: 4),
                      Expanded(
                        child: Semantics(
                          selected: selectedTab == id,
                          child: Tooltip(
                            message: context.t(label),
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
                                  border: Border.all(
                                    color: selectedTab == id
                                        ? tabRing
                                        : Colors.transparent,
                                  ),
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
                                        context.t(label),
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
    final pending = widget.preferences.journal.where((entry) {
      final due = entry.task && !entry.done
          ? entry.due
          : entry.commitment?.when;
      return due != null && localDay(due) == now;
    }).firstOrNull;
    void open(String route) => Navigator.pushNamed(context, route);
    const foreground = editorialInk;
    const secondary = editorialMuted;
    const blue = editorialBlue;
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
            Flexible(
              child: Text(
                context.t('mantralia'),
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
          Text(
            context.t('No pudimos leer tu recorrido. Los datos se conservan.'),
            style: TextStyle(color: secondary),
          ),
        if (active == null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: editorialLine),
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
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.t('5 min · Cuerpo'),
                                style: TextStyle(
                                  color: secondary,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                context.t('Notar el apoyo del cuerpo'),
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
                                backgroundColor: editorialPrimary,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 48),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                              ),
                              onPressed: () => open('/welcome/body'),
                              // At large text sizes the label and arrow
                              // no longer fit side by side.
                              child: LayoutBuilder(
                                builder: (context, inner) =>
                                    MediaQuery.textScalerOf(context).scale(14) >
                                        22
                                    ? Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(context.t('Empezar')),
                                          _icon(
                                            'arrow-right',
                                            Colors.white,
                                            16,
                                          ),
                                        ],
                                      )
                                    : Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              context.t('Empezar'),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          _icon(
                                            'arrow-right',
                                            Colors.white,
                                            16,
                                          ),
                                        ],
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
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.t('${active.title} · ${active.statusLabel}'),
                style: const TextStyle(color: secondary),
              ),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: inkButton,
                  foregroundColor: Colors.white,
                ),
                onPressed: () =>
                    openAction(context, widget.preferences, active.id),
                child: Text(context.t('Continuar')),
              ),
            ],
          ),
        const SizedBox(height: 10),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: foreground,
            minimumSize: const Size(0, 48),
            side: const BorderSide(color: editorialLine),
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
                Text(
                  context.t(
                    'Hacerlo, avanzar una parte o ajustarlo. Puedes registrarlo cuando quieras.',
                  ),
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
                  child: Text(context.t('Ahora no')),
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
            border: Border.all(color: editorialLine),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t('Para hoy'),
                      style: TextStyle(color: blue, fontSize: 13),
                    ),
                    Text(
                      widget.preferences.journalLoadFailed
                          ? context.t('No pudimos leer tus pendientes.')
                          : pending?.commitment?.action ??
                                pending?.note ??
                                context.t('Sin tareas para hoy'),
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
                      child: Text(
                        context.t('Ver pendientes'),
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
                    foregroundColor: inkButton,
                    backgroundColor: buttonSurface,
                    side: const BorderSide(color: editorialLine),
                    minimumSize: const Size(76, 56),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    setState(() => tab = 5);
                    await editStep(context, widget.preferences, notes: true);
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _icon('notebook-pen', inkButton, 20),
                      const SizedBox(height: 3),
                      Text(
                        context.t('Anotar'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, row) {
            final stacked =
                MediaQuery.textScalerOf(context).scale(14) > 20 ||
                row.maxWidth < 300;
            final title = const Heading(
              'Más formas de practicar',
              size: 18,
              color: foreground,
            );
            final link = TextButton(
              onPressed: () => setState(() => tab = 1),
              child: Text(
                context.t('Ver todas'),
                style: TextStyle(color: blue, fontWeight: FontWeight.w700),
              ),
            );
            // At large text sizes both labels no longer share one line.
            return stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [title, link],
                  )
                : Row(
                    children: [
                      Expanded(child: title),
                      link,
                    ],
                  );
          },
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
                for (final (label, route, icon, backdrop) in const [
                  (
                    'Meditar',
                    '/meditations',
                    'flower-2',
                    'today-meditate-backdrop',
                  ),
                  (
                    'Escribir',
                    '/welcome/petition',
                    'notebook-pen',
                    'today-write-backdrop',
                  ),
                  ('Actuar', '/actions', 'list-checks', 'today-act-backdrop'),
                  (
                    'Rituales',
                    '/purpose',
                    'sparkles',
                    'today-rituals-backdrop',
                  ),
                ])
                  SizedBox(
                    width: (box.maxWidth - 8 * (columns - 1)) / columns,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: buttonSurface,
                        foregroundColor: inkButton,
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        side: const BorderSide(color: editorialLine),
                      ),
                      onPressed: () => open(route),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SvgPicture.asset(
                                'assets/icons/$backdrop.svg',
                                key: ValueKey(backdrop),
                                width: 56,
                                height: 44,
                                excludeFromSemantics: true,
                              ),
                              _icon(icon, inkButton, 24),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.t(label),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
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
          Heading(title, size: index == 0 ? 23 : 17, color: editorialInk),
          const SizedBox(height: 4),
          Text(
            context.t(subtitle),
            style: const TextStyle(fontSize: 13, color: editorialMuted),
          ),
          if (index == 0) ...[
            const SizedBox(height: 6),
            Text(
              context.t('Ver meditaciones →'),
              style: TextStyle(
                color: editorialBlue,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
    return Material(
      color: index == 0 ? editorialTint : surface,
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
        const Heading('Explorar', color: editorialInk),
        const SizedBox(height: 14),
        TextField(
          controller: search,
          style: const TextStyle(color: editorialInk),
          cursorColor: editorialBlue,
          onChanged: (value) => setState(() => query = value),
          decoration: InputDecoration(
            hintText: 'Buscar práctica o tema',
            fillColor: surface,
            hintStyle: const TextStyle(color: editorialMuted),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: editorialLine),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: editorialBlue, width: 2),
            ),
            prefixIcon: const Icon(Icons.search, color: editorialBlue),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Borrar búsqueda',
                    onPressed: clear,
                    icon: const Icon(Icons.close, color: editorialMuted),
                  ),
          ),
        ),
        const SizedBox(height: 14),
        if (results.contains(0)) _categoryCard(0),
        if (term.isEmpty) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            style: _exploreButtonStyle,
            onPressed: () => Navigator.pushNamed(context, '/mood'),
            child: Text(context.t('Ayúdame a elegir')),
          ),
        ],
        const SizedBox(height: 12),
        if (results.isEmpty) ...[
          Text(
            context.t('No encontramos esa práctica.'),
            style: TextStyle(color: editorialMuted),
          ),
          TextButton(
            onPressed: clear,
            style: TextButton.styleFrom(
              foregroundColor: editorialBlue,
              minimumSize: const Size(44, 44),
            ),
            child: Text(context.t('Ver todo')),
          ),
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
                style: _exploreButtonStyle,
                onPressed: () => Navigator.pushNamed(context, '/meditations'),
                child: Text(context.t('Todas las guías')),
              ),
              Tooltip(
                message: 'Todavía no disponible',
                child: OutlinedButton(
                  style: _exploreButtonStyle,
                  onPressed: null,
                  child: Text(context.t('Profesionales')),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  ButtonStyle get _exploreButtonStyle => OutlinedButton.styleFrom(
    foregroundColor: editorialBlue,
    side: const BorderSide(color: editorialLine),
  );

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
              icon: const Icon(Icons.arrow_back, color: editorialBlue),
            ),
            Text(
              context.t('EXPLORAR'),
              style: TextStyle(color: editorialMuted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Heading(categories[index].$1, color: editorialInk),
        Text(
          prosperity
              ? 'Dale forma a un proyecto que te importa.'
              : 'Reconoce qué te sostiene en la vida cotidiana.',
          style: const TextStyle(color: editorialMuted),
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
                      color: editorialInk,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      prosperity
                          ? 'Elige una tarea pequeña que acerque tu proyecto a lo que deseas.'
                          : 'Trae a la memoria un gesto, una persona o algo cotidiano que apreciaste hoy.',
                      style: const TextStyle(color: editorialMuted),
                    ),
                    if (prosperity)
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/actions'),
                        style: TextButton.styleFrom(
                          foregroundColor: editorialBlue,
                        ),
                        child: Text(context.t('Explorar acciones →')),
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

  Widget profile() {
    final name = widget.preferences.profileName;
    return Column(
      key: const ValueKey('profile-qRfdx'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 36),
        const Heading('Tú', color: editorialInk, size: 36),
        const SizedBox(height: 5),
        Text(
          context.t('Tu perfil, tu práctica y tus preferencias.'),
          style: TextStyle(color: editorialMuted),
        ),
        const SizedBox(height: 18),
        _profileCard([
          Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact =
                    constraints.maxWidth < 290 ||
                    MediaQuery.textScalerOf(context).scale(14) > 19;
                final identity = Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: editorialSelection,
                      foregroundColor: editorialSelectionInk,
                      child: Text(
                        name.isEmpty
                            ? 'M'
                            : name.characters.first.toUpperCase(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Heading(
                            name.isEmpty ? 'Mi perfil' : name,
                            color: editorialInk,
                            size: 19,
                          ),
                          Text(
                            context.t('Tu espacio personal'),
                            style: TextStyle(
                              color: editorialMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
                final edit = TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: surface,
                    foregroundColor: editorialBlue,
                    minimumSize: const Size(0, 44),
                  ),
                  onPressed: _editProfile,
                  child: Text(
                    context.t('Editar perfil'),
                    textAlign: TextAlign.center,
                  ),
                );
                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [identity, const SizedBox(height: 8), edit],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: identity),
                    const SizedBox(width: 8),
                    SizedBox(width: 132, child: edit),
                  ],
                );
              },
            ),
          ),
        ], color: editorialTint),
        const SizedBox(height: 20),
        const Heading('Tu práctica', size: 20, color: editorialInk),
        const SizedBox(height: 8),
        _profileCard([
          _profileRow(
            'Mi plan de práctica',
            'Encuentra tus prácticas recomendadas.',
            'calendar-check',
            onTap: () => Navigator.pushNamed(context, '/plan'),
          ),
        ]),
        const SizedBox(height: 20),
        const Heading('Accesos rápidos', size: 20, color: editorialInk),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _profileShortcut('Avisos', 'bell')),
            const SizedBox(width: 6),
            Expanded(
              child: _profileShortcut(
                'Anotaciones',
                'book-open',
                onTap: () => setState(() => tab = 5),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(child: _profileShortcut('Guardadas', 'bookmark')),
          ],
        ),
        const SizedBox(height: 20),
        const Heading('Preferencias y cuenta', size: 20, color: editorialInk),
        const SizedBox(height: 8),
        _profileCard([
          _profileRow(
            'Idioma',
            widget.preferences.language == 'pt'
                ? 'Português (Brasil)'
                : 'Español',
            'settings',
            onTap: _chooseLanguage,
          ),
        ]),
        const SizedBox(height: 6),
        _profileCard([
          _profileRow(
            'Configuración',
            'Avisos, audio y privacidad.',
            'settings',
          ),
        ]),
        const SizedBox(height: 6),
        _profileCard([
          _profileRow(
            'Suscripción y compras',
            'Consulta tu plan y gestiona tus compras.',
            'badge-check',
          ),
        ]),
        const SizedBox(height: 6),
        _profileCard([
          _profileRow(
            'Mi espacio de creador',
            'Un espacio para compartir tu experiencia.',
            'briefcase',
          ),
        ]),
      ],
    );
  }

  Widget _profileShortcut(String label, String icon, {VoidCallback? onTap}) =>
      _profileCard([
        InkWell(
          onTap: onTap,
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
              child: Column(
                children: [
                  _icon(icon, editorialBlue, 20),
                  const SizedBox(height: 4),
                  Text(
                    context.t(label),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: editorialInk,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    onTap == null ? context.t('No disponible') : ' ',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: editorialMuted, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        ),
      ]);

  Future<void> _chooseLanguage() async {
    final value = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.t('Idioma')),
        children: [
          for (final (code, label) in const [
            ('es', 'Español'),
            ('pt', 'Português (Brasil)'),
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, code),
              child: Row(
                children: [
                  Expanded(child: Text(label)),
                  if (widget.preferences.language == code)
                    const Icon(Icons.check, size: 20),
                ],
              ),
            ),
        ],
      ),
    );
    if (!mounted || value == null) return;
    try {
      await widget.preferences.setLanguage(value);
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('No se pudo guardar el idioma.'))),
      );
    }
  }

  Future<void> _editProfile() async {
    var name = widget.preferences.profileName;
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.t('Editar perfil')),
        content: TextFormField(
          initialValue: name,
          maxLength: 40,
          decoration: const InputDecoration(labelText: 'Nombre visible'),
          onChanged: (value) => name = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.t('Cancelar')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, name),
            child: Text(context.t('Guardar')),
          ),
        ],
      ),
    );
    if (!mounted || value == null) return;
    try {
      await widget.preferences.saveProfileName(value);
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('No se pudo guardar el nombre.'))),
      );
    }
  }

  Widget _profileCard(List<Widget> rows, {Color color = surface}) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: editorialLine),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0)
            const Divider(
              height: 1,
              color: editorialLine,
              indent: 14,
              endIndent: 14,
            ),
          rows[i],
        ],
      ],
    ),
  );

  Widget _profileRow(
    String title,
    String subtitle,
    String icon, {
    VoidCallback? onTap,
  }) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          _iconTile(
            icon,
            editorialBlue,
            editorialTint,
            size: 40,
            glyphSize: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t(title),
                  style: const TextStyle(
                    color: editorialInk,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  context.t(
                    onTap == null ? '$subtitle No disponible.' : subtitle,
                  ),
                  style: const TextStyle(color: editorialMuted, fontSize: 13),
                ),
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 8),
            _icon('chevron-right', editorialBlue, 18),
          ],
        ],
      ),
    ),
  );

  Widget _link(
    String title,
    String subtitle,
    String icon,
    VoidCallback onTap,
  ) => Container(
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: lineColor)),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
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
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.t(title),
                    style: const TextStyle(
                      color: ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    context.t(subtitle),
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _icon('arrow-up-right', editorialBlue, 18),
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
        Text(
          context.t(
            'Lo que practicas y lo que haces tienen su propio espacio.',
          ),
        ),
        const SizedBox(height: 24),
        if (store.loadFailed)
          LumaCard(
            child: Text(
              context.t(
                'No pudimos leer tu recorrido. Tus datos se conservan. Vuelve a abrir la app para reintentar.',
              ),
            ),
          )
        else ...[
          LumaCard(
            light: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.t('ESTA SEMANA'),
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
                Text(
                  context.t(
                    'Registros declarados por ti. No representan una puntuación de bienestar.',
                  ),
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
          Builder(
            builder: (context) {
              final partial = store.items
                  .where((a) => a.status == ActionStatus.partial)
                  .length;
              final label = partial == 1
                  ? '1 passo com avanço parcial preservado'
                  : '$partial passos com avanço parcial preservado';
              return Text(label, style: const TextStyle(fontSize: 14));
            },
          ),
        ],
        const SizedBox(height: 28),
        const Heading('Volver también\nes continuar.', size: 26),
        const SizedBox(height: 12),
        Text(
          context.t(
            'Tu historial permanece después de una pausa. Descansar, pedir apoyo y aprender también tienen un lugar aquí.',
          ),
        ),
        const SizedBox(height: 22),
        PrimaryButton('Explorar las siete experiencias', onPressed: onProgram),
      ],
    );
  }
}
