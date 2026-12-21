import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/preferences.dart';

class ProfileContent extends StatelessWidget {
  const ProfileContent({super.key, required this.preferences, required this.onTab});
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
      gap: 16,
      children: [
        HeaderRow(
          eyebrow: 'TU RECORRIDO EN MANTRALIA',
          title: 'Perfil',
          subtitle: 'Tus intenciones y preferencias.',
          action: SquareAction(
            icon: 'settings',
            tooltip: 'Preferencias',
            onPressed: () => Navigator.pushNamed(context, '/language'),
          ),
        ),
        Cover(
          image: 'profile_hero',
          height: 222,
          padding: const EdgeInsets.all(12),
          borderColor: M3.gold,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const GlassPill(icon: 'send', label: 'MI PETICIÓN', textColor: M3.body),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: M3.pill,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: M3.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(color: M3.accent, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 120),
                          child: Text(
                            name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              const Text(
                '¿Y si el universo\nestuviera escuchándote?',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  height: 1.03,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Elige una acción que dependa de ti.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  button: true,
                  label: 'Ver mi petición',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.pushNamed(context, '/requests'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: M3.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Glyph('arrow_forward', size: 13),
                          SizedBox(width: 5),
                          Text(
                            'Ver mi petición',
                            style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800),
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Mis intenciones'),
            const SizedBox(height: 7),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: M3.card,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const IconBadge(
                        icon: 'star',
                        color: M3.goldText,
                        background: M3.goldBadge,
                        size: 28,
                        radius: 14,
                        iconSize: 14,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          'Hoy te sientes en ${preferences.energy.toLowerCase()}',
                          style: const TextStyle(color: Color(0xFFF5F7F6), fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: 'Ajustar cómo me siento hoy',
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.pushNamed(context, '/checkin'),
                          child: const IconBadge(
                            icon: 'edit_note',
                            color: M3.accent,
                            background: M3.accentSoft,
                            size: 28,
                            radius: 14,
                            iconSize: 17,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var i = 0; i < priorities.length; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2B403B),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            '${i + 1}  ${priorities[i]}',
                            style: const TextStyle(color: Color(0xFFC3E5C4), fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        Row(
          children: [
            _MetricBox(value: '${priorities.length}/3', label: 'prioridades', icon: 'track_changes', color: M3.accent),
            const SizedBox(width: 8),
            _MetricBox(
              value: '$week/7',
              label: 'esta semana',
              icon: 'calendar_month',
              color: M3.gold,
              onTap: () => Navigator.pushNamed(context, '/plans'),
            ),
            const SizedBox(width: 8),
            _MetricBox(
              value: '${preferences.checkinMinutes} min',
              label: 'duración del plan',
              icon: 'timer',
              color: M3.mint,
              onTap: () => Navigator.pushNamed(context, '/checkin/routine'),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Cuenta y preferencias'),
            const SizedBox(height: 7),
            Panel(
              children: [
                ListRow(
                  icon: 'monitor_heart',
                  iconColor: M3.rose,
                  title: 'Diario de Deja de ser tú',
                  subtitle: 'Revisa las notas de este programa',
                  onTap: () => Navigator.pushNamed(context, '/diary'),
                ),
                ListRow(
                  icon: 'book',
                  title: 'Mis reflexiones',
                  subtitle: 'Notas e intenciones guardadas en este dispositivo',
                  onTap: () => Navigator.pushNamed(context, '/reflections'),
                ),
                ListRow(
                  icon: 'mic',
                  iconColor: M3.mint,
                  title: 'Alarmas y voz',
                  subtitle: 'Recordatorios y voz para tus prácticas',
                  onTap: () => Navigator.pushNamed(context, '/alarms'),
                ),
                ListRow(
                  icon: 'workspace_premium',
                  iconColor: M3.gold,
                  title: 'Plan Mantralia',
                  subtitle: 'Consulta los planes y sus condiciones',
                  onTap: () => Navigator.pushNamed(context, '/subscription'),
                ),
                ListRow(
                  icon: 'tune',
                  title: 'Cómo me siento hoy',
                  subtitle: 'Identifica y registra tu emoción',
                  onTap: () => Navigator.pushNamed(context, '/spin'),
                ),
                ListRow(
                  icon: 'play_circle',
                  title: 'Recorrido de bienvenida',
                  subtitle: 'Vuelve a ver la introducción y el onboarding',
                  onTap: () => Navigator.pushNamed(context, '/intro'),
                ),
                ListRow(
                  icon: 'translate',
                  title: 'Idioma',
                  subtitle: 'Español · Portugués · Inglés',
                  onTap: () => Navigator.pushNamed(context, '/language'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    this.onTap,
  });
  final String value;
  final String label;
  final String icon;
  final Color color;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: onTap != null,
      label: '$value $label',
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 66),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            color: M3.surface,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: M3.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Glyph(icon, color: color, size: 15),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: M3.ink, fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: M3.muted, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
