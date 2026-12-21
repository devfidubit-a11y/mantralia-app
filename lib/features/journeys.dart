import 'package:flutter/material.dart';

import '../core/preferences.dart';
import 'astrology.dart';
import 'guided.dart';
import 'intentions.dart';
import 'mandalas.dart';
import 'reflections.dart';
import 'program_session.dart';

const journeyRoutes = {
  '/reflections',
  '/silva/player',
  '/silva/diary',
  '/silva/completed',
  '/program/deja/player',
  '/astro',
  '/astro/profile',
  '/astro/chart',
  '/astro/unknown',
  '/astro/signs',
  '/astro/sign',
  '/astro/planets',
  '/astro/moon',
  '/astro/transits',
  '/astro/bonds',
  '/astro/journal',
  '/astro/learn',
  '/mirror/hours',
  '/mirror/rituals',
  '/mirror/month',
  '/mirror/day',
  '/mirror/entry',
  '/mirror/mandala',
  '/mirror/reminders',
  '/mirror/shortcuts',
  '/affirmations',
  '/mantra',
  '/wishes',
  '/wishes/map',
  '/wishes/step',
  '/manifest',
  '/prosper',
  '/gratitude',
  '/gratitude/write',
  '/pause/water',
  '/pause/anxiety',
  '/pause/stress',
  '/pause/ikigai',
  '/pause/reconnect',
  '/tao',
  '/tao/guide',
  '/actions',
  '/actions/guide',
  '/actions/step',
  '/actions/history',
};

Widget journeyFor(Preferences p, String name, Object? args) => switch (name) {
  '/silva/player' => ProgramSession(true, args is int ? args : 5),
  '/program/deja/player' => ProgramSession(false, args is int ? args : 2),
  '/silva/diary' => SilvaDiary(
    p,
    args is ProgramJournalEntry ? args.dayIndex : 5,
    finished: args is ProgramJournalEntry && args.finished,
  ),
  '/silva/completed' => SilvaComplete(p),
  '/reflections' => Reflections(p),
  '/mirror/reminders' => MirrorReminders(p),
  '/mirror/shortcuts' => MirrorShortcuts(p),
  _ when name.startsWith('/mirror/') => Mandalas(p, name, args),
  _ when name.startsWith('/astro') => Astrology(p, name, args),
  _ when name.startsWith('/pause/') => GuidedPause(p, name.split('/').last),
  '/affirmations' || '/mantra' => Affirmations(p, personal: name == '/mantra'),
  '/wishes/step' => WishCommitment(p, args is int ? args : null),
  '/wishes' || '/wishes/map' => WishFlow(
    p,
    initial: args is String
        ? args
        : name == '/wishes/map'
        ? 'Mi intención'
        : null,
  ),
  '/manifest' || '/prosper' || '/gratitude' => IntentionPage(p, name),
  '/gratitude/write' => GratitudeNote(p, args is int ? args : 0),
  '/tao' || '/actions' => CollectionPage(name == '/tao'),
  '/tao/guide' || '/actions/guide' => GuidePage(
    p,
    name == '/tao/guide',
    args is int ? args : 0,
  ),
  '/actions/step' => ActionStep(
    p,
    args is int ? args : 2,
    initialTask: args is String ? args : null,
  ),
  '/actions/history' => ActionHistory(p),
  _ => throw ArgumentError.value(name),
};
