import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/guides.dart';
import '../core/preferences.dart';
import 'immersive.dart';
import 'shell.dart';

const _letGo = GuidedSession(
  'Suelta y confía',
  'Cierre consciente',
  7,
  'quick_3',
  instructions: [
    'Recuerda tu intención sin añadirle nuevas condiciones.',
    'Nombra una cosa que puedas hacer hoy y déjala por escrito.',
    'Suelta el aire y vuelve con calma a lo que estabas haciendo.',
  ],
);

// The card copy and route describe the same activity.
const _universeRituals = [
  (
    'Pide con claridad',
    'Escribe una petición',
    'Con diario',
    'plan_1',
    '/wishes',
    null,
  ),
  (
    'Visualizar una intención',
    'Visualización guiada',
    'Con guía',
    'quick_2',
    '/manifest',
    null,
  ),
  (
    'Suelta y confía',
    'Cierre consciente',
    '7 min',
    'quick_3',
    '/immersive/prepare',
    _letGo,
  ),
];

final _anxietyPauses = [
  (
    'Volver al presente',
    'Pausa guiada',
    '${pauses['anxiety']!.minutes} min',
    'plan_baja',
    '/pause/anxiety',
    null,
  ),
  (
    'Pausa con las nubes',
    'Respiración guiada',
    '5 min',
    'quick_1',
    '/immersive/prepare',
    shelfBreathing.first,
  ),
  (
    'Cómo me siento hoy',
    'Identifica tu emoción',
    'Reflexión',
    'anxiety',
    '/spin',
    null,
  ),
];

/// «Peticiones al universo» — mandala3.pen · Screen / Universe Requests.
class UniverseRequestsScreen extends StatelessWidget {
  const UniverseRequestsScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  Widget build(BuildContext context) => _RitualListScreen(
    preferences: preferences,
    title: 'Peticiones al universo',
    filterLabel: 'Peticiones',
    filterIcon: 'send',
    countLabel: '3 rituales de intención',
    items: _universeRituals,
    activeTab: 2,
  );
}

/// «Ansiedad y estrés» — mandala3.pen · Screen / Anxiety and Stress.
class AnxietyStressScreen extends StatelessWidget {
  const AnxietyStressScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  Widget build(BuildContext context) => _RitualListScreen(
    preferences: preferences,
    title: 'Ansiedad y estrés',
    filterLabel: 'Calmarme ahora',
    filterIcon: 'monitor_heart',
    countLabel: '3 pausas de regulación',
    items: _anxietyPauses,
    activeTab: 1,
  );
}

class _RitualListScreen extends StatelessWidget {
  const _RitualListScreen({
    required this.preferences,
    required this.title,
    required this.filterLabel,
    required this.filterIcon,
    required this.countLabel,
    required this.items,
    this.activeTab = 1,
  });
  final Preferences preferences;
  final String title;
  final String filterLabel;
  final String filterIcon;
  final String countLabel;
  final List<(String, String, String, String, String, GuidedSession?)> items;
  final int activeTab;

  @override
  Widget build(BuildContext context) {
    final name = preferences.displayName;
    final initial = name.characters.first.toUpperCase();
    return Celestial(
      tint: const Color(0xFF3C536C),
      child: Stack(
        children: [
          const PlansAtmosphere(),
          Column(
            children: [
              Expanded(
                child: ScreenScroll(
                  gap: 14,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: M3.border, width: 2),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF101819), Color(0xFF3C536C)],
                            ),
                          ),
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            '¡Hola, ${name.split(' ').first}!',
                            style: const TextStyle(
                              color: M3.ink,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        RoundAction(
                          icon: 'arrow_back',
                          label: 'Volver',
                          fill: const Color(0xE6121B22),
                          border: const Color(0x80F7ECD4),
                          iconColor: const Color(0xFFFFF9EF),
                          iconSize: 17,
                          onTap: () => Navigator.maybePop(context),
                        ),
                      ],
                    ),
                    Text(
                      title,
                      style: const TextStyle(
                        color: M3.ink,
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                        height: 0.96,
                        letterSpacing: -1,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 158,
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: M3.bg,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: M3.border, width: 1.2),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    filterLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: M3.ink,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Glyph(filterIcon, size: 18, color: M3.ink),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 230,
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: M3.surface,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: M3.border, width: 1.2),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    countLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: M3.ink,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 28,
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: M3.accentSoft,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: M3.border),
                                  ),
                                  child: Text(
                                    '${items.length}',
                                    style: const TextStyle(
                                      color: M3.ink,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    for (final item in items) _RitualCard(item),
                    if (activeTab == 1)
                      PrimaryAction(
                        label: 'Soltar la tensión',
                        onPressed: () =>
                            Navigator.pushNamed(context, '/pause/stress'),
                      ),
                  ],
                ),
              ),
              TabBarM3(
                index: activeTab,
                onSelect: (i) {
                  const routes = [
                    '/home',
                    '/practices',
                    '/signals',
                    '/profile',
                  ];
                  Navigator.pushReplacementNamed(context, routes[i]);
                },
                onQuick: () => showModalBottomSheet<void>(
                  context: context,
                  backgroundColor: M3.surface,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  builder: (_) => QuickSheet(preferences: preferences),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RitualCard extends StatelessWidget {
  const _RitualCard(this.item);
  final (String, String, String, String, String, GuidedSession?) item;

  @override
  Widget build(BuildContext context) {
    final (title, meta, duration, art, route, session) = item;
    return Semantics(
      button: true,
      label: '$title, $meta, $duration',
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => Navigator.pushNamed(context, route, arguments: session),
        child: Container(
          constraints: const BoxConstraints(minHeight: 192),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: M3.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: M3.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: M3.ink,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meta,
                            style: const TextStyle(
                              color: M3.body,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: M3.accent,
                              shape: BoxShape.circle,
                              border: Border.all(color: M3.border),
                            ),
                            child: const Glyph(
                              'play_arrow',
                              color: M3.onAccent,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Builder(
                builder: (context) {
                  final side = MediaQuery.sizeOf(context).width < 360
                      ? 120.0
                      : 160.0;
                  return SizedBox(
                    width: side,
                    height: side,
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.asset(
                            'assets/m3/$art.jpg',
                            width: side,
                            height: side,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            height: 24,
                            constraints: const BoxConstraints(minWidth: 48),
                            padding: const EdgeInsets.symmetric(horizontal: 7),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: M3.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: M3.border),
                            ),
                            child: Text(
                              duration,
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
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
