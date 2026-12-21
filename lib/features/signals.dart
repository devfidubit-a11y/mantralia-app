import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';

const _readings = [
  ('Mapa natal', 'Identidad y potencial', '5 min', 'wb_sunny', M3.gold, '/astro/profile'),
  ('Ciclo lunar', 'Intención y ciclos', '7 min', 'dark_mode', M3.accent, '/astro/moon'),
  ('Tránsitos', 'Cambios y decisiones', '6 min', 'sync_alt', M3.rose, '/astro/transits'),
  ('Casas astrales', 'Áreas de tu vida', '8 min', 'grid_view', M3.mint, '/astro/learn'),
];

class SignalsContent extends StatefulWidget {
  const SignalsContent({super.key, required this.preferences, required this.onTab});
  final Preferences preferences;
  final ValueChanged<int> onTab;
  @override
  State<SignalsContent> createState() => _SignalsContentState();
}

class _SignalsContentState extends State<SignalsContent> {
  int category = 0;
  static const categories = ['Astrología', 'H. espejo', 'Códigos'];

  @override
  Widget build(BuildContext context) {
    final today = mirrorHourFor(_nowMirror());
    return ScreenScroll(
      gap: 20,
      children: [
        HeaderRow(
          eyebrow: 'TU GUÍA SIMBÓLICA',
          title: 'Señales',
          subtitle: 'Explora tu mapa y tus rituales.',
          action: SquareAction(
            icon: 'person',
            tooltip: 'Abrir perfil',
            onPressed: () => widget.onTab(3),
          ),
        ),
        Container(
          height: 44,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: M3.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: M3.border),
          ),
          child: Row(
            children: [
              for (var i = 0; i < categories.length; i++)
                Expanded(
                  child: ChoiceChipM3(
                    label: categories[i],
                    selected: category == i,
                    height: 36,
                    onTap: () => setState(() => category = i),
                  ),
                ),
            ],
          ),
        ),
        if (category == 0) ...[
          InkWell(
            onTap: () => Navigator.pushNamed(context, '/astro'),
            child: Cover(
              image: 'signals_hero',
              height: 200,
              padding: const EdgeInsets.all(15),
              borderColor: M3.accent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: GlassPill(icon: 'blur_circular', label: 'HOY', iconColor: M3.ink),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Haz visible lo que ya está\npidiendo espacio',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '3 min · mensaje + acción',
                          style: TextStyle(color: M3.body, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF141A1F),
                          border: Border.all(color: const Color(0x85F6E1BA)),
                        ),
                        child: const Glyph('arrow_forward', size: 15, color: Color(0xFFFFF3D7)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          _AstralSummary(
            onTap: () => Navigator.pushNamed(context, '/astro/profile'),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle('Lecturas', trailing: '4 recorridos'),
              const SizedBox(height: 7),
              for (var i = 0; i < _readings.length; i += 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(child: _ReadingTile(_readings[i])),
                      const SizedBox(width: 8),
                      Expanded(child: _ReadingTile(_readings[i + 1])),
                    ],
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle('Rituales y símbolos'),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: _LinkTile(
                      icon: 'schedule',
                      color: M3.accent,
                      title: 'Horas espejo',
                      subtitle: '24 horas espejo',
                      onTap: () => Navigator.pushNamed(context, '/mirror'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _LinkTile(
                      icon: 'tag',
                      color: M3.gold,
                      title: 'Códigos sagrados',
                      subtitle: 'Enfoque y repetición',
                      onTap: () => Navigator.pushNamed(context, '/codes'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
        if (category == 1) ...[
          _MirrorToday(hour: today),
          Panel(
            children: [
              for (final hour in mirrorHours)
                ListRow(
                  icon: 'schedule',
                  title: hour.time,
                  subtitle: hour.headline,
                  onTap: () => Navigator.pushNamed(context, '/mirror/mandala', arguments: mirrorHours.indexOf(hour)),
                ),
            ],
          ),
        ],
        if (category == 2) ...[
          InkWell(
            onTap: () => Navigator.pushNamed(context, '/codes'),
            borderRadius: BorderRadius.circular(24),
            child: const Cover(
              image: 'signals_hero',
              height: 190,
              padding: EdgeInsets.all(15),
              borderColor: M3.gold,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassPill(icon: 'tag', label: 'CÓDIGOS SAGRADOS'),
                  SizedBox(height: 34),
                  Text(
                    'Repite un código\ncon intención.',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.05),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Enfoque y repetición · 6 min',
                    style: TextStyle(color: M3.body, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          Panel(
            children: [
              for (final hour in mirrorHours.take(9))
                ListRow(
                  icon: 'tag',
                  title: hour.code,
                  subtitle: hour.headline,
                  iconColor: M3.gold,
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/codes/setup',
                    arguments: RegExp(r'\d+').firstMatch(hour.code)?.group(0),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

String _nowMirror() {
  final now = DateTime.now();
  final h = now.hour;
  final m = h;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

class _MirrorToday extends StatelessWidget {
  const _MirrorToday({required this.hour});
  final MirrorHour hour;
  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(14),
    radius: 22,
    children: [
      Row(
        children: [
          IconBadge(icon: 'schedule', color: M3.gold, background: M3.goldBadge, border: M3.goldBadgeLine),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${hour.time} · ${hour.headline}',
                  style: const TextStyle(color: M3.ink, fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  hour.affirmation,
                  style: const TextStyle(color: M3.body, fontSize: 13, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      PrimaryAction(
        label: 'Ver las 24 horas',
        onPressed: () => Navigator.pushNamed(context, '/mirror/hours'),
      ),
    ],
  );
}

class _AstralSummary extends StatelessWidget {
  const _AstralSummary({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Crea tu carta astral. Fecha, hora y ciudad, menos de 1 minuto',
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 62),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: M3.surfaceElevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: M3.border),
        ),
        child: Row(
          children: [
            const IconBadge(
              icon: 'explore',
              color: M3.goldText,
              background: M3.goldBadge,
              border: M3.goldBadgeLine,
              size: 40,
              iconSize: 21,
            ),
            const SizedBox(width: 11),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Crea tu carta astral',
                    style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Fecha, hora y ciudad · menos de 1 minuto',
                    style: TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const Glyph('chevron_right', size: 18, color: M3.accent),
          ],
        ),
      ),
    ),
  );
}

class _ReadingTile extends StatelessWidget {
  const _ReadingTile(this.data);
  final (String, String, String, String, Color, String) data;
  @override
  Widget build(BuildContext context) {
    final (title, subtitle, duration, icon, color, route) = data;
    return Semantics(
      button: true,
      label: '$title, $subtitle, $duration',
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => Navigator.pushNamed(context, route, arguments: route == '/astro/learn' ? 2 : null),
        child: Container(
          constraints: const BoxConstraints(minHeight: 90),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: M3.surface,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: M3.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconBadge(
                    icon: icon,
                    color: color,
                    size: 32,
                    radius: 11,
                    iconSize: 17,
                  ),
                  const Spacer(),
                  Text(
                    duration,
                    style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                title,
                style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final String icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$title, $subtitle',
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: M3.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: M3.border),
        ),
        child: Row(
          children: [
            IconBadge(icon: icon, color: color, size: 34, radius: 11, iconSize: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: M3.body, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
