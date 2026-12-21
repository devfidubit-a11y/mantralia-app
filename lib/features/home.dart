import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';

const _methodTiles = [
  ('Método Silva', '10 prácticas', 'psychology', '/silva'),
  ('Visualización Silva', null, 'visibility', '/silva/visual'),
  ('Horas espejo', 'Rituales', 'schedule', '/mirror'),
  ('Frecuencias', 'Sonidos', 'waves', '/frequencies'),
  ('Chakras', '7 centros', 'spa', '/chakras'),
  ('Ciclo lunar', '4 fases', 'dark_mode', '/lunar'),
];

class HomeContent extends StatelessWidget {
  const HomeContent({
    super.key,
    required this.preferences,
    required this.onTab,
  });
  final Preferences preferences;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final name = preferences.displayName.trim().split(RegExp(r'\s+')).first;
    final streak = preferences.journeyCount('streak');
    final minutes = preferences.journeyCount('minutes');
    final practicesDone = preferences.journeyCount('practices');
    final narrow = MediaQuery.sizeOf(context).width < 380;
    return ScreenScroll(
      gap: narrow ? 6 : 8,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      children: [
        PageHeader(title: 'Hola, $name', subtitle: '¿Qué necesitas hoy?'),
        _Hero(
          narrow: narrow,
          onStart: () => Navigator.pushNamed(context, '/wishes'),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 5,
          children: [
            const SectionTitle('Para ti'),
            CompactLinkTile(
              icon: 'graphic_eq',
              title: 'Afirmación de prosperidad',
              subtitle: '8 min · Lectura guiada',
              showArrow: true,
              onTap: () => Navigator.pushNamed(
                context,
                '/player',
                arguments: practiceById('afirmacion'),
              ),
            ),
          ],
        ),
        _Metrics(
          streak: streak,
          minutes: minutes,
          level: 1 + practicesDone ~/ 3,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            const SectionTitle('Métodos'),
            CompactTileGrid(
              children: [
                for (final (title, detail, icon, route) in _methodTiles)
                  CompactLinkTile(
                    title: title,
                    subtitle: narrow ? null : detail,
                    icon: icon,
                    onTap: () => Navigator.pushNamed(context, route),
                  ),
              ],
            ),
          ],
        ),
        CompactTileGrid(
          children: [
            CompactLinkTile(
              icon: 'play_circle',
              title: 'Haz algo por ti',
              onTap: () => Navigator.pushNamed(context, '/actions'),
            ),
            CompactLinkTile(
              icon: 'star',
              title: 'Mis pasos',
              onTap: () => Navigator.pushNamed(context, '/actions/history'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.narrow, required this.onStart});
  final bool narrow;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Cover(
    image: 'home_hero',
    padding: const EdgeInsets.all(13),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: Alignment.topLeft,
          child: GlassPill(icon: 'spa', label: 'RITUAL DE HOY'),
        ),
        SizedBox(height: narrow ? 11 : 18),
        Text(
          'Una intención para hoy',
          style: TextStyle(
            color: Colors.white,
            fontSize: narrow ? 21 : 23,
            fontWeight: FontWeight.w800,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 5),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              backgroundColor: M3.accent,
              foregroundColor: M3.onAccent,
              padding: const EdgeInsets.symmetric(horizontal: 13),
            ),
            onPressed: onStart,
            child: const Text('Escribir mi petición'),
          ),
        ),
      ],
    ),
  );
}

class _Metrics extends StatelessWidget {
  const _Metrics({
    required this.streak,
    required this.minutes,
    required this.level,
  });
  final int streak, minutes, level;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
    children: [
      Row(
        children: [
          for (final (value, label) in [
            ('$streak ${streak == 1 ? 'día' : 'días'}', 'Racha'),
            (
              '${minutes >= 60 ? (minutes / 60).toStringAsFixed(1).replaceAll('.', ',') : minutes} ${minutes >= 60 ? 'h' : 'min'}',
              'Práctica',
            ),
            ('$level', 'Nivel'),
          ])
            Expanded(
              child: Column(
                spacing: 2,
                children: [
                  Text(
                    value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: M3.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: M3.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ],
  );
}
