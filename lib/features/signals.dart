import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';

const _readings = [
  ('Mapa natal', '5 min', 'wb_sunny', M3.gold, '/astro/profile'),
  ('Ciclo lunar', '7 min', 'dark_mode', M3.accent, '/astro/moon'),
  ('Tránsitos', '6 min', 'sync_alt', M3.rose, '/astro/transits'),
  ('Casas astrales', '8 min', 'grid_view', M3.mint, '/astro/learn'),
];

class SignalsContent extends StatefulWidget {
  const SignalsContent({
    super.key,
    required this.preferences,
    required this.onTab,
  });
  final Preferences preferences;
  final ValueChanged<int> onTab;

  @override
  State<SignalsContent> createState() => _SignalsContentState();
}

class _SignalsContentState extends State<SignalsContent> {
  static const categories = ['Astrología', 'H. espejo', 'Códigos'];
  int category = 0;
  int page = 0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final twoColumns = CompactTileGrid.fitsTwoColumns(
        context,
        box.maxWidth - 40,
      );
      final rows = box.maxHeight < 475 ? 2 : 3;
      final perPage = rows * (twoColumns ? 2 : 1);
      final codes = category == 2;
      final hours = codes ? mirrorHours.take(9).toList() : mirrorHours;
      final pages = (hours.length / perPage).ceil();
      final current = page.clamp(0, pages - 1);
      final today = mirrorHours[DateTime.now().hour];

      return ScreenScroll(
        gap: 10,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
        children: [
          HeaderRow(
            title: 'Señales',
            subtitle: 'Explora tu mapa y tus rituales.',
            action: SquareAction(
              icon: 'person',
              tooltip: 'Abrir perfil',
              size: 48,
              onPressed: () => widget.onTab(3),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: M3.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: M3.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Row(
                children: [
                  for (final (index, label) in categories.indexed)
                    Expanded(
                      child: Semantics(
                        selected: category == index,
                        button: true,
                        child: ChoiceChipM3(
                          label: label,
                          selected: category == index,
                          height: MediaQuery.textScalerOf(context)
                              .scale(35)
                              .clamp(48.0, 90.0),
                          onTap: () => setState(() {
                            category = index;
                            page = 0;
                          }),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (category == 0) ...[
            _SignalCover(
              title: 'Haz visible lo que pide espacio',
              subtitle: 'Lectura del día · 3 min',
              icon: 'blur_circular',
              onTap: () => Navigator.pushNamed(context, '/astro'),
            ),
            CompactLinkTile(
              icon: 'explore',
              color: M3.goldText,
              title: 'Crea tu carta astral',
              subtitle: 'Fecha, hora y ciudad',
              showArrow: true,
              onTap: () => Navigator.pushNamed(context, '/astro/profile'),
            ),
            const SectionTitle('Lecturas'),
            CompactTileGrid(
              children: [
                for (final (title, duration, icon, color, route) in _readings)
                  CompactLinkTile(
                    title: title,
                    subtitle: duration,
                    icon: icon,
                    color: color,
                    onTap: () => Navigator.pushNamed(
                      context,
                      route,
                      arguments: route == '/astro/learn' ? 2 : null,
                    ),
                  ),
              ],
            ),
            const SectionTitle('Rituales y símbolos'),
            CompactTileGrid(
              children: [
                CompactLinkTile(
                  icon: 'schedule',
                  title: 'Horas espejo',
                  onTap: () => Navigator.pushNamed(context, '/mirror'),
                ),
                CompactLinkTile(
                  icon: 'tag',
                  color: M3.gold,
                  title: 'Códigos sagrados',
                  onTap: () => Navigator.pushNamed(context, '/codes'),
                ),
              ],
            ),
          ] else ...[
            if (codes)
              _SignalCover(
                title: 'Códigos sagrados',
                subtitle: 'Repite un código con intención.',
                icon: 'tag',
                onTap: () => Navigator.pushNamed(context, '/codes'),
              )
            else
              CompactLinkTile(
                icon: 'schedule',
                color: M3.gold,
                title: '${today.time} · ${today.headline}',
                subtitle: today.affirmation,
                showArrow: true,
                onTap: () => Navigator.pushNamed(
                  context,
                  '/mirror/mandala',
                  arguments: mirrorHours.indexOf(today),
                ),
              ),
            SectionTitle(codes ? 'Elige un código' : 'Elige una hora espejo'),
            CompactTileGrid(
              children: [
                for (final hour in hours.skip(current * perPage).take(perPage))
                  _SymbolTile(hour: hour, codes: codes),
              ],
            ),
            if (pages > 1)
              PageStepper(
                page: current,
                total: pages,
                onChanged: (value) => setState(() => page = value),
              ),
            if (!codes)
              CompactLinkTile(
                icon: 'calendar_month',
                title: 'Ver las 24 horas',
                showArrow: true,
                onTap: () => Navigator.pushNamed(context, '/mirror/hours'),
              ),
          ],
        ],
      );
    },
  );
}

class _SymbolTile extends StatelessWidget {
  const _SymbolTile({required this.hour, required this.codes});
  final MirrorHour hour;
  final bool codes;

  @override
  Widget build(BuildContext context) {
    final sequence = RegExp(r'\d+').firstMatch(hour.code)?.group(0);
    return CompactLinkTile(
      icon: codes ? 'tag' : 'schedule',
      title: codes ? hour.code.replaceFirst('Código sagrado ', '') : hour.time,
      subtitle: hour.headline,
      color: codes ? M3.gold : M3.accent,
      onTap: () => Navigator.pushNamed(
        context,
        codes ? '/codes/setup' : '/mirror/mandala',
        arguments: codes ? sequence : mirrorHours.indexOf(hour),
      ),
    );
  }
}

class _SignalCover extends StatelessWidget {
  const _SignalCover({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title, subtitle, icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Cover(
        image: 'signals_hero',
        borderColor: M3.accent,
        height: MediaQuery.textScalerOf(context).scale(14) <= 17.5 ? 150 : null,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                height: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(subtitle, style: const TextStyle(color: M3.body)),
                ),
                IconBadge(icon: icon, size: 33, radius: 11, iconSize: 18),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
