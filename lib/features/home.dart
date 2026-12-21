import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';

const _methodTiles = [
  ('Método Silva', '10 prácticas', 'psychology', '/silva'),
  ('Visualización Silva', 'Ensayo mental', 'visibility', '/silva/visual'),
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
    final streak = preferences.journeyCount('streak');
    final minutes = preferences.journeyCount('minutes');
    final practicesDone = preferences.journeyCount('practices');
    final level = 1 + practicesDone ~/ 3;
    return ScreenScroll(
      gap: 19,
      children: [
        HeaderRow(
          eyebrow: 'TU MOMENTO DE HOY',
          title: 'Hola, ${_firstName(preferences.displayName)}',
          subtitle: '¿Qué necesitas hoy?',
        ),
        _Hero(onStart: () => _open(context, '/wishes')),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Para ti'),
            const SizedBox(height: 8),
            _RecommendedCard(
              onTap: () =>
                  _open(context, '/player', practiceById('afirmacion')),
            ),
          ],
        ),
        Panel(
          children: [
            ListRow(
              icon: 'play_circle',
              title: 'Haz algo por ti',
              subtitle: 'Siete acciones breves',
              onTap: () => _open(context, '/actions'),
            ),
            ListRow(
              icon: 'star',
              title: 'Mis pasos',
              subtitle: 'Revisa tus avances',
              onTap: () => _open(context, '/actions/history'),
            ),
          ],
        ),
        _Metrics(
          streak: streak,
          minutes: minutes,
          level: level,
          progress: (practicesDone % 3) / 3,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Métodos', trailing: '6 rutas'),
            const SizedBox(height: 8),
            for (var i = 0; i < _methodTiles.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(child: _method(context, _methodTiles[i])),
                    const SizedBox(width: 10),
                    Expanded(child: _method(context, _methodTiles[i + 1])),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _method(BuildContext context, (String, String, String, String) tile) {
    final (title, meta, icon, route) = tile;
    return Semantics(
      button: true,
      label: '$title, $meta',
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => _open(context, route),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: M3.card,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Row(
            children: [
              IconBadge(
                icon: icon,
                color: M3.badgeIcon,
                background: M3.badge,
                size: 36,
                radius: 12,
                iconSize: 22,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFF6F7F5),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: M3.dim,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF141A1F),
                  border: Border.all(color: const Color(0x85F6E1BA)),
                ),
                child: const Glyph(
                  'arrow_outward',
                  color: Color(0xFFFFF3D7),
                  size: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _firstName(String name) => name.trim().split(RegExp(r'\s+')).first;

void _open(BuildContext context, String route, [Object? args]) =>
    Navigator.pushNamed(context, route, arguments: args);

class _Hero extends StatelessWidget {
  const _Hero({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 212),
    child: Cover(
      image: 'home_hero',
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 8,
            children: [
              GlassPill(
                icon: 'spa',
                label: 'RITUAL DE HOY',
                iconColor: Color(0xFFD7ECCB),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const Text(
            'Una intención para hoy',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
              height: 1.04,
            ),
          ),
          const SizedBox(height: 7),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            children: [
              const Text(
                'Petición guiada',
                style: TextStyle(
                  color: Color(0xFFF0F2EF),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Semantics(
                button: true,
                label: 'Escribir una petición',
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: onStart,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD0EDC5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Glyph('play_arrow', color: Color(0xFF163529), size: 16),
                        SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            'Escribir mi petición',
                            style: TextStyle(
                              color: Color(0xFF163529),
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _RecommendedCard extends StatelessWidget {
  const _RecommendedCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Afirmación de prosperidad, 8 minutos',
    child: InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 74),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: M3.card,
          borderRadius: BorderRadius.circular(19),
        ),
        child: Row(
          children: [
            const IconBadge(
              icon: 'graphic_eq',
              color: M3.badgeIcon,
              background: M3.badge,
              size: 44,
              radius: 15,
              iconSize: 24,
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Afirmación de prosperidad',
                    style: TextStyle(
                      color: Color(0xFFF6F7F5),
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '8 min · Lectura guiada',
                    style: TextStyle(
                      color: M3.dim,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: M3.badge,
                shape: BoxShape.circle,
              ),
              child: const Glyph('play_arrow', color: M3.badgeIcon, size: 22),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Metrics extends StatelessWidget {
  const _Metrics({
    required this.streak,
    required this.minutes,
    required this.level,
    required this.progress,
  });
  final int streak;
  final int minutes;
  final int level;
  final double progress;

  @override
  Widget build(BuildContext context) {
    Widget metric({
      required String icon,
      required Color iconColor,
      required Color badgeBg,
      required String label,
      required String value,
      required String unit,
      Widget? footer,
    }) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconBadge(
                  icon: icon,
                  color: iconColor,
                  background: badgeBg,
                  size: 26,
                  radius: 8,
                  iconSize: 16,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: M3.dim,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: M3.ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    unit,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: M3.body,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (footer != null) ...[const SizedBox(height: 6), footer],
          ],
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: M3.card,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          metric(
            icon: 'local_fire_department',
            iconColor: M3.goldText,
            badgeBg: M3.goldBadge,
            label: 'RACHA',
            value: '$streak',
            unit: streak == 1 ? 'día' : 'días',
            footer: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 7; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < streak.clamp(0, 7) ? M3.gold : M3.border,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          metric(
            icon: 'schedule',
            iconColor: M3.mint,
            badgeBg: M3.mintSoft,
            label: 'PRÁCTICA',
            value: minutes >= 60
                ? (minutes / 60).toStringAsFixed(1).replaceAll('.', ',')
                : '$minutes',
            unit: minutes >= 60 ? 'h' : 'min',
          ),
          metric(
            icon: 'workspace_premium',
            iconColor: M3.accent,
            badgeBg: M3.accentSoft,
            label: 'NIVEL',
            value: '$level',
            unit: 'en curso',
            footer: SizedBox(
              width: 76,
              height: 5,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: M3.accentSoft,
                  valueColor: const AlwaysStoppedAnimation(M3.accent),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
