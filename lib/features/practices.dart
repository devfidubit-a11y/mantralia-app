import 'dart:async';

import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';
import 'immersive.dart' show GuidedSession;

const _filters = ['Todas', 'Abundancia', 'Prosperidad', 'Bienestar'];

class PracticesContent extends StatefulWidget {
  const PracticesContent({
    super.key,
    required this.preferences,
    required this.onTab,
  });
  final Preferences preferences;
  final ValueChanged<int> onTab;
  @override
  State<PracticesContent> createState() => _PracticesContentState();
}

class _PracticesContentState extends State<PracticesContent> {
  static const rituals = [
    ('Tarot', 'Una carta y tu reflexión', 'explore', '/tarot', 3),
    ('Códigos sagrados', 'Repetición con intención', 'tag', '/codes', 3),
    ('Astrología', 'Signos, planetas y diario', 'explore', '/astro', 3),
    ('Afirmaciones', 'Encuentra tu frase', 'star', '/affirmations', 3),
    ('Peticiones al universo', 'Escribe un deseo', 'send', '/wishes', 3),
    ('Manifestación', 'Visualizar una intención', 'visibility', '/manifest', 3),
    ('Prosperidad', 'Tu próximo paso', 'star', '/prosper', 2),
    ('Abundancia', 'Tres cosas que valoras', 'spa', '/gratitude', 1),
    ('Horas espejo', '24 horas y 30 días', 'schedule', '/mirror', 3),
    ('Tao', 'Vivir sin forzar', 'waves', '/tao', 3),
    ('Ikigai', 'Lo que te da vida', 'spa', '/pause/ikigai', 3),
    ('Ansiedad', 'Volver al presente', 'monitor_heart', '/pause/anxiety', 3),
    ('Estrés', 'Soltar la tensión', 'waves', '/pause/stress', 3),
    ('Acciones', 'Haz algo por ti', 'play_circle', '/actions', 3),
    (
      'Meditaciones',
      'Atención plena y descanso',
      'spa',
      '/explore/meditations',
      3,
    ),
    ('Respiración', 'Ejercicios guiados', 'waves', '/explore/breathing', 3),
  ];

  int filter = 0, page = 0;
  bool sessions = false;
  String query = '';

  void play(PracticeItem practice) =>
      Navigator.pushNamed(context, '/player', arguments: practice);

  void search() => showModalBottomSheet<void>(
    context: context,
    backgroundColor: M3.surface,
    isScrollControlled: true,
    builder: (_) => _SearchSheet(
      initial: query,
      onSearch: (value) => setState(() {
        query = value.trim();
        page = 0;
      }),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final searching = query.isNotEmpty;
      final filterName = _filters[filter].toLowerCase();
      final featured = practices.first;
      bool matches(String text) =>
          text.toLowerCase().contains(query.toLowerCase());
      final textScale = MediaQuery.textScalerOf(context);
      final twoColumns = CompactTileGrid.fitsTwoColumns(
        context,
        box.maxWidth - 40,
      );
      final illustrated =
          sessions &&
          !searching &&
          twoColumns &&
          box.maxHeight >= 550 &&
          textScale.scale(14) <= 18;
      final showFeatured =
          !searching &&
          !sessions &&
          filter == 0 &&
          box.maxHeight >= 520 &&
          textScale.scale(14) <= 18;
      final rows = box.maxHeight < 440 ? 2 : 3;
      final perPage = illustrated ? 4 : rows * (twoColumns ? 2 : 1);
      final cardHeight = ((box.maxHeight - 260) / 2).clamp(132.0, 174.0);
      final entries = <Widget>[
        if (!sessions || searching)
          for (final (title, subtitle, icon, route, category) in rituals)
            if ((filter == 0 || filter == category) &&
                matches('$title $subtitle'))
              CompactLinkTile(
                icon: icon,
                title: title,
                subtitle: subtitle,
                onTap: () => Navigator.pushNamed(context, route),
              ),
        if (sessions || searching)
          for (final item in practices)
            if ((filter == 0 || item.mood == filterName) && matches(item.title))
              if (illustrated)
                _SessionCard(
                  item: item,
                  onTap: () => play(item),
                  height: cardHeight,
                )
              else
                CompactLinkTile(
                  icon: 'play_circle',
                  title: item.title,
                  subtitle: item.detailMeta,
                  onTap: () => play(item),
                ),
      ];
      final pages = (entries.length / perPage).ceil();
      final current = page.clamp(0, pages > 0 ? pages - 1 : 0);
      return ScreenScroll(
        gap: 10,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
        children: [
          HeaderRow(
            title: 'Prácticas',
            subtitle: 'Elige una práctica para hoy.',
            action: Tooltip(
              message: 'Buscar prácticas',
              excludeFromSemantics: true,
              child: SquareAction(
                icon: 'search',
                tooltip: 'Buscar prácticas',
                size: 48,
                onPressed: search,
              ),
            ),
          ),
          if (showFeatured && current == 0)
            _SessionCard(
              item: featured,
              onTap: () => play(featured),
              featured: true,
            ),
          Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!searching) ...[
                for (final isSession in [false, true])
                  ChoiceChip(
                    selectedColor: M3.accentSoft,
                    showCheckmark: false,
                    labelStyle: const TextStyle(color: M3.ink),
                    label: Text(isSession ? 'Sesiones' : 'Rituales'),
                    selected: sessions == isSession,
                    onSelected: (_) => setState(() {
                      sessions = isSession;
                      page = 0;
                    }),
                  ),
              ],
              PopupMenuButton<int>(
                tooltip: 'Filtrar por intención',
                initialValue: filter,
                onSelected: (index) => setState(() {
                  filter = index;
                  page = 0;
                }),
                itemBuilder: (_) => [
                  for (final (i, label) in _filters.indexed)
                    PopupMenuItem(value: i, child: Text(label)),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          _filters[filter],
                          style: const TextStyle(
                            color: M3.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down,
                        color: M3.accent,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (searching)
            Align(
              alignment: Alignment.centerLeft,
              child: InputChip(
                label: Text('Búsqueda: $query'),
                onDeleted: () => setState(() {
                  query = '';
                  page = 0;
                }),
              ),
            ),
          if (entries.isEmpty)
            const _EmptyLibrary()
          else
            CompactTileGrid(
              children: entries.skip(current * perPage).take(perPage).toList(),
            ),
          if (pages > 1)
            PageStepper(
              page: current,
              total: pages,
              onChanged: (value) => setState(() => page = value),
            ),
        ],
      );
    },
  );
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.item,
    required this.onTap,
    this.featured = false,
    this.height = 138,
  });

  final PracticeItem item;
  final VoidCallback onTap;
  final bool featured;
  final double height;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Cover(
        image: item.art,
        radius: 18,
        height: height,
        padding: const EdgeInsets.all(10),
        gradient: const [Color(0x20101013), Color(0xF9101013)],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            if (featured)
              const Text(
                'SESIÓN DESTACADA',
                style: TextStyle(
                  color: M3.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            Text(
              item.title,
              style: TextStyle(
                color: Colors.white,
                fontSize: featured ? 20 : 14,
                height: 1.14,
                fontWeight: FontWeight.w800,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    featured ? item.detailMeta : '${item.minutes} min',
                    style: const TextStyle(color: M3.body, fontSize: 12),
                  ),
                ),
                IconBadge(
                  icon: 'play_arrow',
                  size: featured ? 38 : 27,
                  radius: 16,
                  iconSize: featured ? 21 : 16,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: M3.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: M3.border),
    ),
    child: const Text(
      'No hay prácticas con ese nombre. Prueba con otra palabra.',
      style: TextStyle(color: M3.body, fontSize: 14),
    ),
  );
}

class _SearchSheet extends StatefulWidget {
  const _SearchSheet({required this.initial, required this.onSearch});
  final String initial;
  final ValueChanged<String> onSearch;
  @override
  State<_SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<_SearchSheet> {
  late final controller = TextEditingController(text: widget.initial);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Buscar práctica',
            style: TextStyle(
              color: M3.ink,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          TextFieldM3(
            controller: controller,
            hint: 'Escribe un nombre...',
            icon: 'search',
            suffix: IconButton(
              tooltip: 'Aplicar búsqueda',
              icon: const Glyph('arrow_forward', color: M3.accent),
              onPressed: () {
                widget.onSearch(controller.text);
                Navigator.pop(context);
              },
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                widget.onSearch('');
                Navigator.pop(context);
              },
              child: const Text('Limpiar'),
            ),
          ),
        ],
      ),
    ),
  );
}

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({
    super.key,
    required this.preferences,
    required this.practice,
  });
  final Preferences preferences;
  final PracticeItem practice;
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  Timer? timer;
  int elapsed = 0;
  bool savingFavorite = false;

  int get total => widget.practice.minutes * 60;
  bool get playing => timer?.isActive ?? false;
  List<String> get favorites =>
      (widget.preferences.journey['favorite_practices'] as List?)
          ?.whereType<String>()
          .toList() ??
      [];
  bool get liked => favorites.contains(widget.practice.id);

  @override
  void initState() {
    super.initState();
    start();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void start() {
    final offset = elapsed;
    timer = Timer.periodic(const Duration(seconds: 1), (tick) {
      setState(() => elapsed = (offset + tick.tick).clamp(0, total));
      if (elapsed == total) tick.cancel();
    });
  }

  void seek(int seconds) {
    setState(() {
      final resume = playing;
      timer?.cancel();
      elapsed = seconds.clamp(0, total);
      if (resume && elapsed < total) start();
    });
  }

  Future<void> toggleFavorite() async {
    if (savingFavorite) return;
    setState(() => savingFavorite = true);
    final saved = favorites;
    final id = widget.practice.id;
    if (!saved.remove(id)) saved.add(id);
    try {
      await widget.preferences.saveJourney({'favorite_practices': saved});
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar el favorito.')),
      );
    } finally {
      if (mounted) setState(() => savingFavorite = false);
    }
  }

  Future<void> openQueue() async {
    if (playing) setState(() => timer?.cancel());
    final selected = await Navigator.pushNamed(
      context,
      '/queue',
      arguments: true,
    );
    if (mounted && selected is PracticeItem) {
      Navigator.pushReplacementNamed(context, '/player', arguments: selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.practice;
    final height = MediaQuery.sizeOf(context).height;
    final short = height < 700;
    final position = elapsed / total;
    String clock(int s) =>
        '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
    return Celestial(
      tint: const Color(0xFF50475E),
      child: Column(
        children: [
          Expanded(
            child: ScreenScroll(
              gap: short ? 9 : 14,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              children: [
                DetailHeader(
                  title: 'Práctica en silencio',
                  actionLabel: 'Abrir lista de sesiones',
                  onAction: openQueue,
                ),
                Center(
                  child: SizedBox(
                    width: 320,
                    height: (height - 405).clamp(118.0, 320.0),
                    child: Cover(
                      image: p.art,
                      radius: 28,
                      padding: const EdgeInsets.all(12),
                      align: Alignment.topLeft,
                      gradient: const [Color(0x00101013), Color(0x66101013)],
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.category,
                            style: const TextStyle(
                              color: M3.accent,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.25,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            p.title,
                            style: const TextStyle(
                              color: M3.ink,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${p.minutes} min · Temporizador',
                            style: const TextStyle(
                              color: M3.body,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      button: true,
                      toggled: liked,
                      label: liked
                          ? 'Quitar de favoritos'
                          : 'Guardar en favoritos',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: savingFavorite ? null : toggleFavorite,
                        child: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: M3.surface,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: M3.border),
                          ),
                          child: Icon(
                            liked ? Icons.favorite : Icons.favorite_border,
                            color: M3.rose,
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (p.description.isNotEmpty)
                  Text(p.description, style: const TextStyle(color: M3.body)),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: M3.surface,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: M3.border),
                  ),
                  child: Column(
                    children: [
                      Semantics(
                        label: 'Progreso de la sesión',
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 5,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 6,
                            ),
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 14,
                            ),
                            activeTrackColor: M3.accent,
                            inactiveTrackColor: M3.accentSoft,
                            thumbColor: M3.accent,
                          ),
                          child: Slider(
                            value: position,
                            onChanged: (v) => seek((v * total).round()),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            clock(elapsed),
                            style: const TextStyle(
                              color: M3.body,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            clock(total),
                            style: const TextStyle(
                              color: M3.body,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _RoundControl(
                            icon: 'replay_10',
                            size: 44,
                            label: 'Retroceder 10 segundos',
                            onTap: () => seek(elapsed - 10),
                          ),
                          Semantics(
                            button: true,
                            label: playing ? 'Pausar' : 'Reanudar',
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => setState(() {
                                if (playing) {
                                  timer?.cancel();
                                } else {
                                  if (elapsed == total) elapsed = 0;
                                  start();
                                }
                              }),
                              child: Container(
                                width: 68,
                                height: 68,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: M3.accentSoft,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: M3.accent),
                                ),
                                child: Glyph(
                                  playing ? 'pause' : 'play_arrow',
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                          _RoundControl(
                            icon: 'forward_10',
                            size: 44,
                            label: 'Avanzar 10 segundos',
                            onTap: () => seek(elapsed + 10),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!short)
                  Semantics(
                    button: true,
                    label: 'Abrir lista de sesiones',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(19),
                      onTap: openQueue,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 60),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: M3.surface,
                          borderRadius: BorderRadius.circular(19),
                          border: Border.all(color: M3.border),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 64,
                              height: 38,
                              child: Stack(
                                children: [
                                  Positioned(
                                    left: 0,
                                    child: _Preview('practice_1'),
                                  ),
                                  Positioned(
                                    left: 14,
                                    child: _Preview('player_art'),
                                  ),
                                  Positioned(
                                    left: 26,
                                    child: _Preview('practice_4'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Lista de sesiones',
                                    style: TextStyle(
                                      color: M3.ink,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'Abundancia · Prosperidad · Bienestar',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: M3.muted,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Glyph(
                              'chevron_right',
                              size: 17,
                              color: M3.muted,
                            ),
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
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview(this.image);
  final String image;
  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: M3.surface, width: 2),
      image: DecorationImage(
        image: AssetImage('assets/m3/$image.jpg'),
        fit: BoxFit.cover,
      ),
    ),
  );
}

class _RoundControl extends StatelessWidget {
  const _RoundControl({
    required this.icon,
    required this.size,
    required this.label,
    required this.onTap,
  });
  final String icon;
  final double size;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: M3.surfaceElevated,
          shape: BoxShape.circle,
          border: Border.all(color: M3.border),
        ),
        child: Glyph(icon, size: 20),
      ),
    ),
  );
}

class QueueScreen extends StatefulWidget {
  const QueueScreen({
    super.key,
    required this.preferences,
    this.returnSelection = false,
  });
  final Preferences preferences;
  final bool returnSelection;
  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {
  int filter = 0, page = 0;

  @override
  Widget build(BuildContext context) => Celestial(
    child: LayoutBuilder(
      builder: (context, box) {
        final items = queueItems
            .where(
              (item) =>
                  filter == 0 || item.mood == _filters[filter].toLowerCase(),
            )
            .toList();
        final count =
            box.maxHeight < 520 ||
                MediaQuery.textScalerOf(context).scale(14) > 19
            ? 2
            : 3;
        final pages = (items.length / count).ceil();
        final current = page.clamp(0, pages == 0 ? 0 : pages - 1);
        return ScreenScroll(
          gap: 8,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
          children: [
            DetailHeader(
              title: 'Lista de sesiones',
              actionIcon: 'close',
              onAction: () => Navigator.maybePop(context),
            ),
            Wrap(
              spacing: 6,
              children: [
                for (final (i, title) in _filters.indexed)
                  ChoiceChip(
                    selectedColor: M3.accentSoft,
                    checkmarkColor: M3.accent,
                    labelStyle: const TextStyle(color: M3.ink),
                    label: Text(title),
                    selected: filter == i,
                    onSelected: (_) => setState(() {
                      filter = i;
                      page = 0;
                    }),
                  ),
              ],
            ),
            for (final practice in items.skip(current * count).take(count))
              _QueueRow(
                practice: practice,
                onTap: () {
                  if (widget.returnSelection) {
                    Navigator.pop(context, practice);
                  } else {
                    Navigator.pushReplacementNamed(
                      context,
                      '/player',
                      arguments: practice,
                    );
                  }
                },
              ),
            if (pages > 1)
              PageStepper(
                page: current,
                total: pages,
                onChanged: (value) => setState(() => page = value),
              ),
          ],
        );
      },
    ),
  );
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({required this.practice, required this.onTap});
  final PracticeItem practice;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${practice.title}, ${practice.detailMeta}',
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: M3.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: M3.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Image.asset(
                'assets/m3/queue_${queueItems.indexOf(practice) + 1}.jpg',
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    Container(width: 64, height: 64, color: M3.card),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    practice.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: M3.ink,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      height: 1.14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    practice.detailMeta,
                    style: const TextStyle(
                      color: M3.body,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconBadge(
              icon: 'volume_up',
              color: M3.onAccent,
              background: M3.accent,
              size: 37,
              radius: 19,
              iconSize: 17,
            ),
          ],
        ),
      ),
    ),
  );
}

class MethodScreen extends StatelessWidget {
  const MethodScreen({
    super.key,
    required this.preferences,
    required this.method,
  });
  final Preferences preferences;
  final MethodInfo method;

  @override
  Widget build(BuildContext context) {
    final routes = method.routes;
    final audioUnavailable = method.id == 'frecuencias';

    void prepare(MethodRoute route) {
      if (audioUnavailable) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'El audio de ${route.title} no está disponible en esta versión.',
            ),
          ),
        );
        return;
      }
      final theme = route.subtitle.split(' · ').first;
      Navigator.pushNamed(
        context,
        '/immersive/prepare',
        arguments: GuidedSession(
          route.title,
          theme,
          route.minutes,
          method.hero,
          instructions: [
            'Busca una postura cómoda y respira a tu ritmo.',
            method.id == 'lunar'
                ? 'Piensa en un ejemplo concreto para esta fase: $theme.'
                : 'Piensa en una situación de hoy relacionada con ${theme.toLowerCase()}.',
            'Elige un gesto pequeño que puedas llevar a tu día.',
          ],
        ),
      );
    }

    return Celestial(
      tint: method.tint,
      child: ScreenScroll(
        gap: 20,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          DetailHeader(
            title: method.id == 'silva' ? 'Método Silva' : 'Rituales',
          ),
          Cover(
            image: method.hero,
            height: 278,
            padding: const EdgeInsets.all(15),
            borderColor: M3.accent,
            align: Alignment.topLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                GlassPill(icon: 'star', label: method.eyebrow),
                const Spacer(),
                Text(
                  method.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 1.04,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  audioUnavailable
                      ? 'Consulta las sesiones previstas. Los audios aún no están disponibles.'
                      : method.subtitle,
                  style: const TextStyle(
                    color: M3.body,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(
                'EXPLORA LAS SESIONES',
                trailing: '${routes.length} rutas',
              ),
              const SizedBox(height: 8),
              Panel(
                children: [
                  for (final route in routes)
                    ListRow(
                      icon: route.icon,
                      iconColor: route.color,
                      title: route.title,
                      subtitle: audioUnavailable
                          ? route.subtitle
                          : '${route.subtitle.split(' · ').first} · ${route.minutes} min',
                      onTap: () => prepare(route),
                    ),
                ],
              ),
            ],
          ),
          if (routes.isNotEmpty && !audioUnavailable)
            PrimaryAction(
              label: 'Preparar ${routes.first.title}',
              icon: 'play_arrow',
              onPressed: () => prepare(routes.first),
            ),
        ],
      ),
    );
  }
}
