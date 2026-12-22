import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/preferences.dart';

class AlarmsScreen extends StatefulWidget {
  const AlarmsScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<AlarmsScreen> createState() => _AlarmsScreenState();
}

class _AlarmsScreenState extends State<AlarmsScreen> {
  String voice = 'Serena';
  bool active = true;

  @override
  Widget build(BuildContext context) {
    final alarms = widget.preferences.alarms;
    final first = alarms.isEmpty ? null : alarms.first;
    final time = first?.time ?? '06:45';
    return Celestial(
      tint: const Color(0xFF3B6260),
      child: ScreenScroll(
        gap: 22,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          HeaderRow(
            title: 'Alarmas',
            subtitle: 'Despierta con una intención y la voz que prefieras.',
            action: SquareAction(
              icon: 'add',
              tooltip: 'Nueva alarma',
              onPressed: () => Navigator.pushNamed(context, '/alarm/new'),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: M3.surfaceElevated,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: M3.accent),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const GlassPill(icon: 'wb_sunny', label: 'MAÑANA', iconColor: M3.gold),
                    const Spacer(),
                    Semantics(
                      toggled: active,
                      label: 'Alarma activa',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(13),
                        onTap: () => setState(() => active = !active),
                        child: Container(
                          width: 44,
                          height: 26,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: active ? M3.accent : M3.border,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Align(
                            alignment: active ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(color: M3.bg, shape: BoxShape.circle),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  time,
                  style: const TextStyle(color: M3.ink, fontSize: 36, fontWeight: FontWeight.w800, height: 1.05),
                ),
                const SizedBox(height: 4),
                Text(
                  first?.intention ?? 'Afirmación de abundancia para empezar el día',
                  style: const TextStyle(color: M3.body, fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Glyph('mic', color: M3.accent, size: 16),
                    const SizedBox(width: 7),
                    Text(
                      'Voz seleccionada · ${first?.voice ?? 'Serena'}',
                      style: const TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle('Voces'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _VoiceCard(
                      name: 'Serena',
                      note: 'Cálida y serena',
                      image: 'alarm_serena',
                      selected: voice == 'Serena',
                      onTap: () => setState(() => voice = 'Serena'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _VoiceCard(
                      name: 'Clara',
                      note: 'Nítida y pausada',
                      image: 'alarm_clara',
                      selected: voice == 'Clara',
                      onTap: () => setState(() => voice = 'Clara'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle('Mis rutinas'),
              const SizedBox(height: 8),
              Panel(
                children: [
                  for (final a in alarms)
                    ListRow(
                      icon: 'notifications',
                      title: a.intention,
                      subtitle: '${a.time} · ${_daysLabel(a.days)}',
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: M3.surface,
                          title: Text(a.intention, style: const TextStyle(color: M3.ink, fontSize: 17)),
                          content: const Text('¿Quieres quitar esta rutina?', style: TextStyle(color: M3.body)),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
                            TextButton(
                              onPressed: () async {
                                await widget.preferences.removeAlarm(a);
                                if (ctx.mounted) Navigator.pop(ctx);
                              },
                              child: const Text('Quitar'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (alarms.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('Todavía no tienes rutinas.', style: TextStyle(color: M3.muted, fontSize: 13)),
                    ),
                ],
              ),
            ],
          ),
          PrimaryAction(
            label: 'Crear una alarma',
            icon: 'add',
            onPressed: () => Navigator.pushNamed(context, '/alarm/new'),
          ),
        ],
      ),
    );
  }
}

String _daysLabel(List<int> days) {
  const names = {1: 'Lun', 2: 'Mar', 3: 'Mié', 4: 'Jue', 5: 'Vie', 6: 'Sáb', 7: 'Dom'};
  if (days.length == 7) return 'Todos los días';
  if (days.length == 5 && days.every((d) => d <= 5)) return 'Lun–Vie';
  return days.map((d) => names[d] ?? '').join(' ');
}

class _VoiceCard extends StatelessWidget {
  const _VoiceCard({
    required this.name,
    required this.note,
    required this.image,
    required this.selected,
    required this.onTap,
  });
  final String name;
  final String note;
  final String image;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: '$name, $note',
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: M3.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? M3.accent : M3.border),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset('assets/m3/$image.jpg', width: double.infinity, height: 95, fit: BoxFit.cover),
            ),
            const SizedBox(height: 6),
            Text(name, style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(note, style: const TextStyle(color: M3.muted, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
          ],
        ),
      ),
    ),
  );
}

class NewAlarmScreen extends StatefulWidget {
  const NewAlarmScreen({super.key, required this.preferences});
  final Preferences preferences;
  @override
  State<NewAlarmScreen> createState() => _NewAlarmScreenState();
}

class _NewAlarmScreenState extends State<NewAlarmScreen> {
  int hour = 6;
  int minute = 45;
  final days = <int>{1, 2, 3, 4, 5};
  String voice = 'Serena';
  String intention = 'Afirmación de abundancia';
  bool saving = false;
  String? error;

  static const dayLabels = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
  static const intentions = [
    'Afirmación de abundancia',
    'Decreto de prosperidad',
    'Gratitud y afirmaciones',
  ];

  Future<void> save() async {
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await widget.preferences.saveAlarm(
        SavedAlarm(
          hour: hour,
          minute: minute,
          days: (days.toList()..sort()),
          intention: intention,
          voice: voice,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => error = 'No pudimos guardar la alarma. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Celestial(
      tint: const Color(0xFF316669),
      child: ScreenScroll(
        gap: 20,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          DetailHeader(title: 'Nueva alarma'),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CREA UNA RUTINA QUE TE ACOMPAÑE',
                style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1.25),
              ),
              SizedBox(height: 4),
              Text(
                'Elige el momento y la intención',
                style: TextStyle(color: M3.ink, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5),
              ),
              SizedBox(height: 4),
              Text(
                'Configura una práctica corta con la voz que prefieras.',
                style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: M3.surfaceElevated,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: M3.border),
            ),
            child: Column(
              children: [
                const Text('HORA', style: TextStyle(color: M3.muted, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Stepper(
                      value: hour,
                      label: 'Hora',
                      onUp: () => setState(() => hour = (hour + 1) % 24),
                      onDown: () => setState(() => hour = (hour + 23) % 24),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Text(':', style: TextStyle(color: M3.muted, fontSize: 34, fontWeight: FontWeight.w800)),
                    ),
                    _Stepper(
                      value: minute,
                      label: 'Minutos',
                      onUp: () => setState(() => minute = (minute + 5) % 60),
                      onDown: () => setState(() => minute = (minute + 55) % 60),
                    ),
                  ],
                ),
                const Text('a. m. · São Paulo', style: TextStyle(color: M3.accent, fontSize: 13, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('REPETIR', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
              const SizedBox(height: 7),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (var d = 1; d <= 7; d++)
                    Semantics(
                      button: true,
                      selected: days.contains(d),
                      label: 'Día ${dayLabels[d - 1]}',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setState(() => days.contains(d) ? days.remove(d) : days.add(d)),
                        child: Container(
                          width: 40,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: days.contains(d) ? M3.accent : M3.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: days.contains(d) ? M3.accent : M3.border),
                          ),
                          child: Text(
                            dayLabels[d - 1],
                            style: TextStyle(
                              color: days.contains(d) ? M3.onAccent : M3.muted,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('INTENCIÓN', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
              const SizedBox(height: 7),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final item in intentions)
                    Semantics(
                      button: true,
                      selected: intention == item,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() => intention = item),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                          decoration: BoxDecoration(
                            color: intention == item ? M3.accentSoft : M3.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: intention == item ? M3.accent : M3.border),
                          ),
                          child: Text(
                            item,
                            style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: intention == item ? FontWeight.w800 : FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('VOZ', style: TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
              const SizedBox(height: 7),
              Row(
                children: [
                  for (final v in ['Serena', 'Clara'])
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: v == 'Serena' ? 8 : 0),
                        child: Semantics(
                          button: true,
                          selected: voice == v,
                          label: 'Voz $v',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(17),
                            onTap: () => setState(() => voice = v),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: M3.surface,
                                borderRadius: BorderRadius.circular(17),
                                border: Border.all(color: voice == v ? M3.accent : M3.border),
                              ),
                              child: Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.asset(
                                      'assets/m3/${v == 'Serena' ? 'alarm_serena' : 'alarm_clara'}.jpg',
                                      width: double.infinity,
                                      height: 90,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(v, style: const TextStyle(color: M3.ink, fontSize: 13, fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 4),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (error != null) ErrorNote(error!),
          PrimaryAction(
            label: saving ? 'Guardando...' : 'Guardar alarma',
            icon: 'notifications',
            onPressed: saving ? null : save,
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.label, required this.onUp, required this.onDown});
  final int value;
  final String label;
  final VoidCallback onUp;
  final VoidCallback onDown;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Semantics(
        button: true,
        label: 'Subir $label',
        child: IconButton(onPressed: onUp, icon: const Glyph('chevron_right', size: 20, color: M3.muted)),
      ),
      Semantics(
        label: '$label $value',
        child: Text(
          value.toString().padLeft(2, '0'),
          style: const TextStyle(color: M3.ink, fontSize: 44, fontWeight: FontWeight.w800, letterSpacing: -1, height: 1),
        ),
      ),
      Semantics(
        button: true,
        label: 'Bajar $label',
        child: IconButton(onPressed: onDown, icon: const Glyph('chevron_left', size: 20, color: M3.muted)),
      ),
    ],
  );
}
