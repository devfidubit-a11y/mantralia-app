import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';
import 'home.dart';
import 'first_practice.dart';
import 'practices.dart';
import 'profile.dart';
import 'signals.dart';

const _tabs = [
  ('Inicio', 'home'),
  ('Prácticas', 'play_circle'),
  ('Señales', 'explore'),
  ('Perfil', 'person'),
];

class TabBarM3 extends StatelessWidget {
  const TabBarM3({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onQuick,
  });
  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onQuick;

  @override
  Widget build(BuildContext context) {
    Widget tab(int i) {
      final active = index == i;
      final (label, icon) = _tabs[i];
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          label: label,
          child: InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: () => onSelect(i),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: active ? M3.accentSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Glyph(icon, color: active ? M3.accent : M3.muted, size: 22),
                  const SizedBox(height: 3),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          color: active ? M3.accent : M3.muted,
                          fontSize: 12,
                          height: 1.1,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Container(
        height: 64,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: M3.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: M3.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x220D2230),
              blurRadius: 16,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            tab(0),
            tab(1),
            SizedBox(
              width: MediaQuery.sizeOf(context).width < 360 ? 54 : 76,
              height: 50,
              child: Center(
                child: Semantics(
                  button: true,
                  label: 'Acciones rápidas',
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onQuick,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: M3.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const Glyph('add', color: M3.onAccent, size: 28),
                    ),
                  ),
                ),
              ),
            ),
            tab(2),
            tab(3),
          ],
        ),
      ),
    );
  }
}

/// Menús de «Mis planes» (vNKrg y W44MHC).
class QuickSheet extends StatelessWidget {
  const QuickSheet({super.key, required this.preferences, this.guided = false});
  final Preferences preferences;
  final bool guided;

  @override
  Widget build(BuildContext context) {
    final saved = preferences.mirrorShortcuts;
    final time = saved.isEmpty
        ? preferences.mirrorActive.firstOrNull ?? '12:12'
        : mirrorHours[saved.first].time;
    final options = guided
        ? const [
            (
              'monitor_heart',
              'Control del estrés',
              'Pausas guiadas',
              '/anxiety',
            ),
            ('send', 'Peticiones', 'Rituales', '/wishes'),
            ('repeat', 'Frecuencias', '432 · 528 Hz', '/frequencies'),
            ('neurology', 'Método Silva', '10 sesiones', '/program/silva'),
            ('tag', 'Códigos sagrados', 'Enfoque', '/codes'),
            ('star', 'Tarot', 'Espejo diario', '/tarot'),
            ('schedule', 'Horas espejo', '24 momentos', '/mirror/hours'),
            ('explore', 'Ver todas', 'Explorar', '/practices'),
          ]
        : [
            ('spa', 'Cómo me siento', '2 min · ahora', '/spin'),
            (
              'play_arrow',
              'Práctica de hoy',
              'Volver al presente',
              '/pause/anxiety',
            ),
            if (saved.length == 2)
              (
                'schedule',
                'Horas espejo',
                '$time · ${mirrorHours[saved.last].time}',
                '/mirror/shortcuts',
              )
            else
              ('schedule', 'Hora espejo', '$time · 3 min', '/mirror/mandala'),
            ('send', 'Petición al universo', 'Escribir y soltar', '/wishes'),
          ];
    void open(String route) {
      final navigator = Navigator.of(context);
      navigator.pop();
      navigator.pushNamed(
        route,
        arguments: route == '/mirror/mandala'
            ? int.tryParse(time.split(':').first)
            : null,
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: M3.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            if (!guided)
              const Text(
                'ACCIONES RÁPIDAS',
                style: TextStyle(
                  color: M3.accent,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.bold,
                ),
              ),
            Text(
              guided ? 'Prácticas guiadas' : '¿Por dónde quieres empezar?',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: M3.ink,
              ),
            ),
            if (guided) ...[
              const Text(
                'Elige cómo quieres acompañarte hoy',
                style: TextStyle(color: M3.body),
              ),
              Material(
                color: M3.bg,
                borderRadius: BorderRadius.circular(18),
                child: ListRow(
                  icon: 'self_improvement',
                  title: 'Meditación guiada',
                  subtitle: 'Respira y observa · 8 min',
                  onTap: () => open('/explore/moment'),
                ),
              ),
            ],
            LayoutBuilder(
              builder: (context, box) {
                final columns =
                    box.maxWidth >= MediaQuery.textScalerOf(context).scale(280)
                    ? 2
                    : 1;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final (icon, title, detail, route) in options)
                      SizedBox(
                        width: (box.maxWidth + 12) / columns - 12,
                        child: Material(
                          color: guided ? M3.surfaceElevated : M3.bg,
                          borderRadius: BorderRadius.circular(16),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => open(route),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      IconBadge(
                                        icon: icon,
                                        size: 34,
                                        iconSize: 18,
                                        radius: 12,
                                      ),
                                      if (!guided)
                                        const Icon(Icons.north_east, size: 17),
                                    ],
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      color: M3.ink,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    detail,
                                    style: const TextStyle(
                                      color: M3.body,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            if (!guided)
              TextButton(
                onPressed: () => open('/anxiety'),
                child: const Text('Ansiedad y estrés'),
              ),
          ],
        ),
      ),
    );
  }
}

class TabShell extends StatefulWidget {
  const TabShell({super.key, required this.preferences, this.initialTab = 0});
  final Preferences preferences;
  final int initialTab;
  @override
  State<TabShell> createState() => _TabShellState();
}

class _TabShellState extends State<TabShell> {
  late int tab = widget.initialTab;

  void select(int value) => setState(() => tab = value);

  static const _tints = [
    Color(0xFF316669),
    Color(0xFF444770),
    Color(0xFF684D47),
    Color(0xFF3C536C),
  ];

  @override
  Widget build(BuildContext context) => Celestial(
    tint: _tints[tab.clamp(0, 3)],
    child: Column(
      children: [
        Expanded(
          child: ListenableBuilder(
            listenable: widget.preferences,
            builder: (context, _) => switch (tab) {
              0
                  when widget.preferences.journey['first_practice_start']
                      is String =>
                FirstPracticeHome(widget.preferences, embedded: true),
              0 => HomeContent(preferences: widget.preferences, onTab: select),
              1 => PracticesContent(
                preferences: widget.preferences,
                onTab: select,
              ),
              2 => SignalsContent(
                preferences: widget.preferences,
                onTab: select,
              ),
              _ => ProfileContent(
                preferences: widget.preferences,
                onTab: select,
              ),
            },
          ),
        ),
        TabBarM3(
          index: tab,
          onSelect: select,
          onQuick: () => showModalBottomSheet<void>(
            context: context,
            backgroundColor: M3.surface,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            builder: (_) => QuickSheet(preferences: widget.preferences),
          ),
        ),
      ],
    ),
  );
}
