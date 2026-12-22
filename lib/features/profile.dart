import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/preferences.dart';

const _accountLinks = [
  ('edit_note', 'Mis reflexiones', '/reflections'),
  ('calendar_month', 'Diario de Deja de ser tú', '/diary'),
  ('mic', 'Alarmas y voz', '/alarms'),
  ('workspace_premium', 'Plan Mantralia', '/subscription'),
  ('tune', 'Cómo me siento hoy', '/spin'),
  ('translate', 'Idioma', '/language'),
  ('play_circle', 'Recorrido de bienvenida', '/intro'),
];

class ProfileContent extends StatelessWidget {
  const ProfileContent({
    super.key,
    required this.preferences,
    required this.onTab,
  });
  final Preferences preferences;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final name = preferences.displayName;
    final priorities = preferences.priorities.isEmpty
        ? const ['Abundancia', 'Prosperidad', 'Bienestar']
        : preferences.priorities;
    final week = preferences.journeyCount('weekDays');

    return ScreenScroll(
      gap: 10,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      children: [
        HeaderRow(
          title: 'Perfil',
          subtitle: 'Tus intenciones y preferencias.',
          action: SquareAction(
            icon: 'settings',
            tooltip: 'Preferencias de idioma',
            size: 48,
            onPressed: () => Navigator.pushNamed(context, '/language'),
          ),
        ),
        _ProfileCover(name: name),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            const SectionTitle('Mis intenciones'),
            Panel(
              padding: const EdgeInsets.fromLTRB(10, 2, 7, 8),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Hoy · ${preferences.moodLabel}',
                        style: const TextStyle(
                          color: M3.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Ajustar cómo me siento hoy',
                      icon: const Glyph(
                        'edit_note',
                        color: M3.accent,
                        size: 20,
                      ),
                      onPressed: () => Navigator.pushNamed(context, '/checkin'),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    for (final priority in priorities)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: M3.accentSoft,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          child: Text(
                            priority,
                            style: const TextStyle(
                              color: M3.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            _MetricBox(value: '${priorities.length}/3', label: 'prioridades'),
            _MetricBox(
              value: '$week/7',
              label: 'esta semana',
              onTap: () => Navigator.pushNamed(context, '/plans'),
            ),
            _MetricBox(
              value: '${preferences.checkinMinutes} min',
              label: 'duración',
              onTap: () => Navigator.pushNamed(context, '/checkin/routine'),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            const SectionTitle('Cuenta y preferencias'),
            CompactTileGrid(
              children: [
                for (final (icon, title, route) in _accountLinks)
                  CompactLinkTile(
                    icon: icon,
                    title: title,
                    onTap: () => Navigator.pushNamed(context, route),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileCover extends StatelessWidget {
  const _ProfileCover({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => Cover(
    image: 'profile_hero',
    borderColor: M3.gold,
    height: MediaQuery.textScalerOf(context).scale(14) <= 17.5 ? 132 : null,
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 19,
            height: 1.12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Text(
          'Mi petición',
          style: TextStyle(color: M3.body, fontSize: 13),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              backgroundColor: M3.surface,
              foregroundColor: M3.accent,
              padding: const EdgeInsets.symmetric(horizontal: 11),
            ),
            onPressed: () => Navigator.pushNamed(context, '/requests'),
            icon: const Glyph('arrow_forward', size: 16),
            label: const Text('Ver mi petición'),
          ),
        ),
      ],
    ),
  );
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({required this.value, required this.label, this.onTap});
  final String value, label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Material(
      color: M3.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: M3.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 2,
              children: [
                Text(
                  value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: M3.ink,
                    fontSize: 15,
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
        ),
      ),
    ),
  );
}
