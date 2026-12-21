import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/preferences.dart';
import '../core/wishes.dart';
import 'intentions.dart';
import 'ritual_page.dart';

class Reflections extends StatelessWidget {
  const Reflections(this.preferences, {super.key});
  final Preferences preferences;

  static const sections = {
    'astro_entries': ('Astrología', ['question', 'reflection', 'action']),
    'pause_entries': ('Pausa guiada', ['practice', 'answer']),
    'tao_entries': ('Tao', ['practice', 'note']),
    'action_entries': ('Mis pasos', ['task', 'outcome', 'note']),
    'mandala_entries': ('Horas espejo', ['time', 'intention', 'step']),
    'affirmation_entries': ('Afirmaciones', ['phrase', 'action']),
    'wish_entries': ('Peticiones', ['topic', 'wish', 'step', 'time']),
    'gratitude_entries': (
      'Abundancia',
      ['Un gesto', 'Una persona', 'Un momento'],
    ),
    'silva_entries': ('Método Silva', ['practice', 'note']),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: preferences,
    builder: (context, _) => journal(context),
  );

  Widget journal(BuildContext context) {
    final entries =
        [
          for (final section in sections.entries)
            for (final row in notes(preferences, section.key))
              (
                date: DateTime.tryParse('${row['at']}')?.toLocal(),
                title: section.value.$1,
                wishId: section.key == 'wish_entries' ? row['id'] : null,
                detail: [
                  if (reminderDate(row) case final scheduled?)
                    wishTime(context, scheduled),
                  for (final field in section.value.$2)
                    if (row[field] case String value when value.isNotEmpty)
                      value,
                ].join('\n'),
              ),
        ]..sort(
          (a, b) => (b.date?.millisecondsSinceEpoch ?? 0).compareTo(
            a.date?.millisecondsSinceEpoch ?? 0,
          ),
        );
    final dates = MaterialLocalizations.of(context);
    return Celestial(
      tint: const Color(0xFF203535),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              children: [
                const BackButton(),
                Expanded(
                  child: Text(
                    'Mis reflexiones',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const Mark(light: true),
              ],
            ),
          ),
          if (entries.isEmpty)
            const Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Aquí verás las reflexiones que guardes al terminar tus prácticas.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                itemCount: entries.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final item = entries[i];
                  return Tile(
                    item.date == null
                        ? item.title
                        : '${item.title} · ${dates.formatCompactDate(item.date!)}',
                    detail: item.detail,
                    tap: item.wishId is int
                        ? () => openPage(context, '/wishes/step', item.wishId)
                        : null,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
