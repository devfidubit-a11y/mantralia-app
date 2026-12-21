import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/design.dart';
import '../core/mirror_days.dart';
import '../core/preferences.dart';
import 'guided.dart';
import 'ritual_page.dart';

const _rituals = {
  0: (
    'Descanso',
    'Una pausa antes de descansar',
    'No necesito resolverlo todo esta noche.',
  ),
  7: (
    'Enfoque',
    'Una prioridad para hoy',
    'Hoy protejo el tiempo para lo que importa.',
  ),
  11: (
    'Intención',
    'Elige algo que quieras hacer',
    'Puedo elegir una acción para acercarme a lo que deseo.',
  ),
  12: ('Pausa', 'Haz una pausa', 'Puedo hacer una pausa y elegir de nuevo.'),
  17: (
    'Recursos',
    'Reconoce tus recursos',
    'Nombro una habilidad o un apoyo que tengo hoy.',
  ),
  22: (
    'Gratitud',
    'Agradece y cierra el día',
    'Puedo agradecer lo vivido y dar por terminado el día.',
  ),
};

class Mandalas extends StatefulWidget {
  const Mandalas(this.p, this.route, this.args, {super.key});
  final Preferences p;
  final String route;
  final Object? args;
  @override
  State<Mandalas> createState() => _MandalasState();
}

class _MandalasState extends State<Mandalas> with JourneySave<Mandalas> {
  late final seed = widget.args is (int, int)
      ? widget.args as (int, int)
      : (0, widget.args is int ? widget.args as int : 11);
  late int day = seed.$1.clamp(0, 29);
  late int h = seed.$2.clamp(0, 23);
  String intention = '', step = '';
  int stage = 0;
  int? firstHour;
  void go(int n) => setState(() => stage = n);
  void open(String page, [int? hour]) =>
      openPage(context, '/mirror/$page', (day, hour ?? h));
  @override
  Widget build(BuildContext context) {
    final hour = mirrorHours[h], entry = mirrorDays[day];
    final ritual = _rituals[h];
    final time = hour.time;
    const header = 'Horas espejo';
    final art = 'assets/m3/hour$h.webp';
    switch (widget.route) {
      case '/mirror/hours':
        return JourneyPage(
          header,
          '¿Qué hora viste?',
          'Elige una hora para hacer una pausa de tres minutos.',
          content: [
            for (final (n, period) in const [
              'Madrugada',
              'Mañana',
              'Tarde',
              'Noche',
            ].indexed) ...[
              Text(
                period,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _NumberGrid(
                [for (final item in mirrorHours.skip(n * 6).take(6)) item.time],
                h - n * 6,
                (i) => setState(() => h = n * 6 + i),
              ),
            ],
            TextButton(
              onPressed: () => open('rituals'),
              child: const Text('Ver los seis rituales'),
            ),
          ],
          button: 'Explorar $time',
          next: () => open('mandala'),
        );
      case '/mirror/rituals':
        return JourneyPage(
          header,
          '¿Qué necesitas recordar hoy?',
          'Elige un mandala para tu pausa de tres minutos.',
          content: [
            TileGrid([
              for (final n in _rituals.keys)
                Material(
                  color: M3.surface,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => open('mandala', n),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Image.asset(
                          'assets/m3/hour$n.webp',
                          fit: BoxFit.cover,
                          height: 82,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            '${mirrorHours[n].time}\n${_rituals[n]!.$1} · 3 min',
                            style: const TextStyle(height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ]),
            const Text('Puedes practicar a cualquier hora.'),
          ],
          button: 'Ver las 24 horas espejo',
          next: () => open('hours'),
        );
      case '/mirror/month':
        return JourneyPage(
          header,
          'Una pausa cada día para recordar tus deseos.',
          'Explora 24 horas espejo para meditar cada día.',
          content: [
            _NumberGrid(
              List.generate(30, (n) => '${n + 1}'),
              day,
              (n) => setState(() => day = n),
            ),
            Tile(
              'Día ${day + 1} · ${entry.title}',
              detail: '24 afirmaciones · Un mandala por hora',
            ),
          ],
          button: 'Explorar el día ${day + 1}',
          next: () => open('day'),
        );
      case '/mirror/day':
        final tall = MediaQuery.sizeOf(context).height >= 760;
        final largeText = MediaQuery.textScalerOf(context).scale(16) > 21;
        final perPage = tall && !largeText ? 4 : 3;
        final pages = (mirrorHours.length / perPage).ceil();
        final current = ((firstHour ?? h) ~/ perPage).clamp(0, pages - 1);
        return JourneyPage(
          header,
          'Día ${day + 1} · ${entry.title}',
          'Elige la hora. No necesitas esperar al reloj.',
          content: [
            for (final (i, item)
                in mirrorHours.indexed.skip(current * perPage).take(perPage))
              Tile(
                item.time,
                detail: entry.messages[i],
                thumb: 'hour$i',
                tap: () => open('entry', i),
              ),
            PageStepper(
              page: current,
              total: pages,
              onChanged: (value) => setState(() => firstHour = value * perPage),
            ),
          ],
        );
      case '/mirror/entry':
        return JourneyPage(
          header,
          time,
          'Día ${day + 1} · ${entry.title}',
          art: 'hour$h',
          content: [
            Tile(entry.messages[h], detail: hour.code),
            Text(
              hour.affirmation,
              style: const TextStyle(fontSize: 18, height: 1.45),
            ),
            Tile('Un gesto para ti', detail: hour.gesture),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => setState(() => h = (h + 23) % 24),
                  child: const Text('← Hora'),
                ),
                TextButton(
                  onPressed: () => open('mandala'),
                  child: const Text('Mi reflexión'),
                ),
                TextButton(
                  onPressed: () => setState(() => h = (h + 1) % 24),
                  child: const Text('Hora →'),
                ),
              ],
            ),
          ],
          button: 'Ver las 24 horas del día',
          next: () => Navigator.pop(context),
        );
      default:
        void back() => go(stage - 1);
        return StepView(
          first: stage == 0,
          back: back,
          child: switch (stage) {
            0 => JourneyPage(
              'Antes del mandala',
              '¿Qué deseas hoy?',
              'Escribe tu intención antes de empezar.',
              content: [
                Tile(
                  time,
                  detail: "${ritual?.$1 ?? hour.theme} · 3 min",
                  number: 1,
                ),
                NoteField('Hoy quiero…', intention, (v) => intention = v),
                Tile('Leer guía', detail: ritual?.$3 ?? hour.affirmation),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(art, height: 190, fit: BoxFit.cover),
                ),
                if (h == 18)
                  Tile(
                    '18:18 · Reconectar',
                    tap: () => openPage(context, '/pause/reconnect'),
                  ),
              ],
              button: 'Comenzar mi mandala · 3 min',
              next: () => go(1),
              secondary: TextButton(
                onPressed: () => Navigator.pushReplacementNamed(
                  context,
                  '/mirror/hours',
                  arguments: (day, h),
                ),
                child: const Text('Cambiar de hora'),
              ),
            ),
            1 => JourneyPage(
              'Horas espejo · Ritual simbólico',
              time,
              ritual?.$2 ?? entry.messages[h],
              back: back,
              content: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(art, height: 270, fit: BoxFit.cover),
                ),
                TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => Dialog.fullscreen(
                      backgroundColor: M3.bg,
                      child: SafeArea(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(art, fit: BoxFit.contain),
                            Align(
                              alignment: Alignment.topRight,
                              child: CloseButton(
                                onPressed: () => Navigator.pop(ctx),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  child: const Text('Pantalla completa'),
                ),
                Text(
                  ritual?.$3 ?? hour.affirmation,
                  textAlign: TextAlign.center,
                ),
                Countdown(3, () => go(2), autostart: false),
              ],
              button: 'Elegir mi próximo paso',
              next: () => go(2),
            ),
            _ => JourneyPage(
              '$time · Después del ritual',
              '¿Qué paso puedes dar hoy?',
              'Elige una acción que esté en tus manos.',
              back: back,
              content: [
                Tile(
                  'Mi intención',
                  detail: intention.trim().isEmpty
                      ? ritual?.$3 ?? hour.affirmation
                      : intention.trim(),
                ),
                NoteField('El paso que elijo', step, (v) => step = v),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(art, height: 184, fit: BoxFit.cover),
                ),
              ],
              button: 'Guardar mi intención',
              next: saving
                  ? null
                  : () => save(widget.p, 'mandala_entries', {
                      'day': day + 1,
                      'time': time,
                      'intention': intention.trim().isEmpty
                          ? ritual?.$3 ?? hour.affirmation
                          : intention.trim(),
                      'step': step.trim(),
                    }, then: () => Navigator.pop(context)),
              secondary: TextButton(
                onPressed: () => open('reminders'),
                child: const Text('Elegir un recordatorio'),
              ),
            ),
          },
        );
    }
  }
}

class _NumberGrid extends StatelessWidget {
  const _NumberGrid(this.labels, this.selected, this.select);
  final List<String> labels;
  final int selected;
  final ValueChanged<int> select;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns =
          ((box.maxWidth + 6) / MediaQuery.textScalerOf(context).scale(60))
              .floor()
              .clamp(1, 6);
      return Wrap(
        spacing: 6,
        runSpacing: 12,
        children: [
          for (final (i, label) in labels.indexed)
            SizedBox(
              width: (box.maxWidth + 6) / columns - 6,
              child: Semantics(
                selected: i == selected,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 56),
                    side: i == selected
                        ? null
                        : const BorderSide(color: M3.border),
                    textStyle: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    backgroundColor: i == selected ? M3.accent : M3.surface,
                    foregroundColor: i == selected ? M3.bg : M3.ink,
                  ),
                  onPressed: () => select(i),
                  child: Text(label),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class MirrorReminders extends StatefulWidget {
  const MirrorReminders(this.p, {super.key});
  final Preferences p;
  @override
  State<MirrorReminders> createState() => _MirrorRemindersState();
}

class _MirrorRemindersState extends State<MirrorReminders> {
  late final hours = widget.p.mirrorShortcuts.toSet();
  late bool enabled = widget.p.mirrorEnabled;
  late bool sound = widget.p.mirrorSound;
  late bool quietNight = widget.p.mirrorQuietNight;
  bool choosing = false;
  bool saving = false;
  bool blocked = false;
  bool waitingForSettings = false;
  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onResume: () {
        if (waitingForSettings && blocked) {
          waitingForSettings = false;
          update(request: false);
        }
      },
    );
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> settings() async {
    waitingForSettings = true;
    try {
      if (await widget.p.reminders!.openSettings()) return;
    } catch (_) {
      // The notification settings shortcut is not available on every device.
    }
    waitingForSettings = false;
    if (mounted) {
      message('Abre Ajustes del teléfono y busca Mantralia en Notificaciones.');
    }
  }

  Future<void> update({bool skip = false, bool request = true}) async {
    if (saving) return;
    final p = widget.p;
    final service = p.reminders;
    final notify = !skip && service != null && enabled;
    if (notify && hours.isEmpty) {
      setState(() => choosing = true);
      message('Elige una hora para activar los avisos.');
      return;
    }
    setState(() => saving = true);
    try {
      final allowed = notify && await service.permitted(request: request);
      if (!mounted) return;
      if (blocked && !skip && !allowed) return;
      final selected = skip && service == null ? <int>[] : hours.toList();
      await p.saveMirrorSettings(
        selected,
        enabled: allowed,
        sound: sound,
        quietNight: quietNight,
      );
      if (!mounted) return;
      if (notify && !allowed) {
        setState(() => blocked = true);
        return;
      }
      if (selected.isEmpty || skip) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacementNamed(context, '/mirror/shortcuts');
      }
    } catch (_) {
      if (mounted) {
        message('No se pudieron actualizar los avisos. Vuelve a intentarlo.');
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void edit() => setState(() {
    blocked = false;
    waitingForSettings = false;
  });

  @override
  Widget build(BuildContext context) {
    final mobile = widget.p.reminders != null;
    if (blocked) {
      return StepView(
        first: false,
        back: edit,
        child: JourneyPage(
          'Recordatorios · permiso',
          'Los avisos están bloqueados.',
          'Actívalos en Ajustes para recibir el recordatorio.',
          back: edit,
          content: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: Icon(Icons.schedule, size: 17, color: M3.accent),
                backgroundColor: M3.accentSoft,
                shape: StadiumBorder(),
                side: BorderSide.none,
                labelStyle: TextStyle(color: M3.accent),
                label: Text('Avisos bloqueados'),
              ),
            ),
            for (final (i, h) in hours.indexed)
              Tile(
                _rituals[h]?.$2 ?? mirrorHours[h].theme,
                detail: '${mirrorHours[h].time} · Guardamos tu elección',
                number: i + 1,
              ),
          ],
          button: 'Abrir Ajustes del teléfono',
          next: saving ? null : settings,
          secondary: TextButton(
            onPressed: saving ? null : () => update(skip: true),
            child: const Text('Seguir sin avisos'),
          ),
        ),
      );
    }
    return JourneyPage(
      'Atajos y avisos',
      'Horas espejo en tu pantalla.',
      mobile
          ? '24 imágenes y mensajes. Los avisos los eliges tú.'
          : '24 imágenes y mensajes. Elige hasta dos atajos.',
      titleSize: 27,
      content: [
        const _ShortcutPreview(),
        JourneyButton(
          'Cómo usar los atajos',
          () => showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Atajos en Inicio'),
              content: const Text(
                'Elige una o dos horas y guarda tus preferencias. En Inicio, toca + y después Hora espejo para abrir tu pausa.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Entendido'),
                ),
              ],
            ),
          ),
        ),
        if (mobile)
          SwitchListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            contentPadding: EdgeInsets.zero,
            title: const Text('Avisos diarios'),
            value: enabled,
            onChanged: saving
                ? null
                : (v) => setState(() {
                    enabled = v;
                    if (v && hours.isEmpty) choosing = true;
                  }),
          )
        else
          const Text('Atajos opcionales', style: TextStyle(color: M3.accent)),
        Tile(
          mobile ? 'Horas de aviso' : 'Horas para tus atajos',
          detail: hours.isEmpty
              ? 'Sin horas elegidas'
              : hours.map((i) => mirrorHours[i].time).join(' · '),
          tap: () => setState(() => choosing = !choosing),
        ),
        if (choosing) ...[
          const Text('Elige hasta dos horas.'),
          Wrap(
            spacing: 6,
            children: [
              for (int i = quietNight ? 7 : 0; i < (quietNight ? 23 : 24); i++)
                FilterChip(
                  label: Text(mirrorHours[i].time),
                  selected: hours.contains(i),
                  onSelected: saving || hours.length >= 2 && !hours.contains(i)
                      ? null
                      : (v) => setState(() {
                          if (v) {
                            hours.add(i);
                          } else {
                            hours.remove(i);
                          }
                        }),
                ),
            ],
          ),
        ],
        if (mobile) ...[
          _Option(
            'Sonido del aviso',
            sound ? 'Sonido del teléfono' : 'En silencio',
            sound,
            saving ? null : (v) => setState(() => sound = v),
          ),
          _Option(
            'Descanso nocturno',
            '23:00–07:00 · sin avisos en ese tramo',
            quietNight,
            saving
                ? null
                : (v) => setState(() {
                    quietNight = v;
                    if (v) hours.removeWhere((h) => h < 7 || h >= 23);
                  }),
          ),
        ] else ...[
          const Tile(
            'Avisos del teléfono no disponibles',
            detail: 'Las horas se guardan como atajos en la app.',
          ),
          const Tile(
            'Descanso nocturno',
            detail: '23:00–07:00 · sin avisos en ese tramo',
          ),
        ],
      ],
      button: 'Guardar preferencias',
      next: saving ? null : update,
      secondary: TextButton(
        onPressed: saving ? null : () => update(skip: true),
        child: const Text('Seguir sin avisos'),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option(this.title, this.detail, this.value, this.change);
  final String title, detail;
  final bool value;
  final ValueChanged<bool>? change;

  @override
  Widget build(BuildContext context) => Material(
    color: M3.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: M3.border),
    ),
    child: SwitchListTile(
      title: Text(title),
      subtitle: Text(detail),
      value: value,
      onChanged: change,
    ),
  );
}

class _ShortcutPreview extends StatelessWidget {
  const _ShortcutPreview();

  @override
  Widget build(BuildContext context) => Material(
    color: M3.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: M3.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => openPage(context, '/mirror/mandala', 11),
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: .4,
                heightFactor: 1,
                child: Image.asset('assets/m3/hour19.webp', fit: BoxFit.cover),
              ),
            ),
          ),
          FractionallySizedBox(
            widthFactor: .6,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: const [
                  Text(
                    'Hora espejo',
                    style: TextStyle(color: M3.accent, fontSize: 12),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '11:11',
                      style: TextStyle(
                        fontSize: 32,
                        height: 1.1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    'Elige una acción pequeña para acercarte a lo que quieres.',
                    style: TextStyle(fontSize: 13),
                  ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Text(
                        'Abrir pausa',
                        style: TextStyle(
                          color: M3.accent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(Icons.north_east, color: M3.accent, size: 16),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class MirrorShortcuts extends StatelessWidget {
  const MirrorShortcuts(this.p, {super.key});
  final Preferences p;

  @override
  Widget build(BuildContext context) {
    final hours = p.mirrorShortcuts;
    return JourneyPage(
      'Recordatorios · Horas espejo',
      p.reminders == null
          ? 'Los avisos no están disponibles.'
          : p.mirrorEnabled
          ? 'Avisos diarios programados.'
          : 'Tus atajos están listos.',
      hours.isEmpty
          ? 'Puedes abrir una pausa desde la app.'
          : 'Guardamos tus atajos en Inicio. Toca + para volver a ellos.',
      content: [
        for (final (i, h) in hours.indexed)
          Tile(
            mirrorHours[h].time,
            number: i + 1,
            detail: _rituals[h]?.$2 ?? mirrorHours[h].theme,
            tap: () => openPage(context, '/mirror/mandala', h),
          ),
      ],
      button: 'Elegir mis horas',
      next: () => Navigator.pushReplacementNamed(context, '/mirror/reminders'),
      secondary: TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(p.reminders == null ? 'Seguir sin avisos' : 'Volver'),
      ),
    );
  }
}
