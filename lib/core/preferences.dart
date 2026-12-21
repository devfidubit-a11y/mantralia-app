import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'reminders.dart';

class SavedAlarm {
  const SavedAlarm({
    required this.hour,
    required this.minute,
    required this.days,
    required this.intention,
    required this.voice,
  });
  final int hour;
  final int minute;
  final List<int> days;
  final String intention;
  final String voice;

  factory SavedAlarm.fromJson(Map<String, dynamic> v) => SavedAlarm(
    hour: v['hour'] as int? ?? 6,
    minute: v['minute'] as int? ?? 45,
    days: (v['days'] as List?)?.map((e) => e as int).toList() ?? const [1, 2, 3, 4, 5],
    intention: v['intention'] as String? ?? 'Afirmación de abundancia',
    voice: v['voice'] as String? ?? 'Serena',
  );

  Map<String, dynamic> toJson() => {
    'hour': hour,
    'minute': minute,
    'days': days,
    'intention': intention,
    'voice': voice,
  };

  String get time =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

class Preferences extends ChangeNotifier {
  Preferences(this.storage, {bool withDefaultAlarm = true, this.reminders}) {
    welcomeSeen = storage.getBool('welcomeSeen') ?? false;
    name = storage.getString('name') ?? '';
    language = storage.getString('language') ?? 'es';
    priorities = List.unmodifiable(storage.getStringList('priorities') ?? const []);
    final raw = storage.getString('journey');
    if (raw != null) {
      try {
        journey = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {
        journey = {};
      }
    }
    final rawAlarms = storage.getString('alarms');
    if (rawAlarms != null) {
      try {
        alarms.addAll((jsonDecode(rawAlarms) as List).map((e) => SavedAlarm.fromJson(e as Map<String, dynamic>)));
      } catch (_) {
        alarms.clear();
      }
    }
    if (withDefaultAlarm && alarms.isEmpty) {
      alarms.add(const SavedAlarm(hour: 6, minute: 45, days: [1, 2, 7], intention: 'Afirmación de abundancia', voice: 'Serena'));
    }
    final rawMirror = storage.getStringList('mirrorActive');
    mirrorActive = List.unmodifiable(rawMirror ?? const ['08:08', '11:11', '12:12', '22:22']);
  }

  final SharedPreferences storage;
  bool welcomeSeen = false;
  late String name;
  late String language;
  late List<String> priorities;
  Map<String, dynamic> journey = {};
  final List<SavedAlarm> alarms = [];
  late List<String> mirrorActive;

  final LocalReminders? reminders;
  bool get mirrorQuietNight => journey['mirror_quiet_night'] != false;
  bool get mirrorSound => journey['mirror_sound'] != false;
  bool get mirrorEnabled => journey['mirror_enabled'] == true;

  Future<void> saveMirrorSettings(List<int> hours, {
    required bool enabled,
    required bool sound,
    required bool quietNight,
  }) async {
    if (hours.length > 2 || hours.toSet().length != hours.length ||
        hours.any((h) => h < 0 || h >= 24 || (quietNight && (h < 7 || h >= 23)))) {
      throw ArgumentError.value(hours);
    }
    final service = reminders;
    final active = enabled && hours.isNotEmpty && service != null;
    final replace = service != null && (active || mirrorEnabled);
    try {
      if (replace) await service.replace(active ? hours : [], sound: sound);
      await saveJourney({
        'mirror_reminders': hours,
        'mirror_enabled': active,
        'mirror_sound': sound,
        'mirror_quiet_night': quietNight,
      });
    } catch (_) {
      if (replace) {
        await service.replace(mirrorEnabled ? mirrorShortcuts : [], sound: mirrorSound);
      }
      rethrow;
    }
  }

  List<int> get mirrorShortcuts => (journey['mirror_reminders'] as List?)
      ?.whereType<int>()
      .where((i) => i >= 0 && i < 24 && (!mirrorQuietNight || (i >= 7 && i < 23)))
      .toSet()
      .take(2)
      .toList() ?? const [];
  int mirrorMinutes = 8;
  String energy = 'Impulso disponible';
  String? intention;
  int minutes = 5;

  String get displayName => name.trim().isEmpty ? 'Luna García' : name.trim();

  Future<void> _setBool(String key, bool value) async {
    if (!await storage.setBool(key, value)) throw StateError('No se pudo guardar.');
  }

  bool get onboardingDone => storage.getBool('onboardingDone') ?? false;

  Future<void> finishWelcome() async {
    await _setBool('welcomeSeen', true);
    welcomeSeen = true;
    notifyListeners();
  }

  Future<void> finishOnboarding() async {
    await _setBool('onboardingDone', true);
    await _setBool('welcomeSeen', true);
    welcomeSeen = true;
    notifyListeners();
  }

  Future<void> saveName(String value) async {
    if (!await storage.setString('name', value.trim())) throw StateError('No se pudo guardar tu nombre.');
    name = value.trim();
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (!await storage.setString('language', code)) throw StateError('No se pudo guardar el idioma.');
    language = code;
    notifyListeners();
  }

  Future<void> savePriorities(List<String> values) async {
    if (values.length > 3) throw ArgumentError('Elige hasta tres prioridades.');
    if (!await storage.setStringList('priorities', List.of(values))) throw StateError('No se pudieron guardar tus prioridades.');
    priorities = List.unmodifiable(values);
    notifyListeners();
  }

  Future<void> saveJourney(Map<String, dynamic> values) async {
    final next = {...journey, ...values};
    if (!await storage.setString('journey', jsonEncode(next))) throw StateError('No se pudo guardar tu recorrido.');
    journey = next;
    if (values['energy'] is String) energy = values['energy'] as String;
    if (values['intention'] is String) intention = values['intention'] as String;
    if (values['minutes'] is int) minutes = values['minutes'] as int;
    notifyListeners();
  }

  int journeyCount(String key) => (journey[key] as int?) ?? 0;

  Future<void> markJourney(String key, {int? value, String? text}) async {
    await saveJourney({key: value ?? (journeyCount(key) + 1), '${key}_text': ?text});
  }

  Future<void> saveAlarm(SavedAlarm alarm) async {
    final existing = alarms.indexWhere((a) => a.hour == alarm.hour && a.minute == alarm.minute);
    if (existing >= 0) {
      alarms[existing] = alarm;
    } else {
      alarms.insert(0, alarm);
    }
    await _writeAlarms();
  }

  Future<void> removeAlarm(SavedAlarm alarm) async {
    alarms.remove(alarm);
    await _writeAlarms();
  }

  Future<void> _writeAlarms() async {
    if (!await storage.setString('alarms', jsonEncode(alarms.map((a) => a.toJson()).toList()))) {
      throw StateError('No se pudo guardar la alarma.');
    }
    notifyListeners();
  }

  Future<void> toggleMirrorHour(String time) async {
    final next = [...mirrorActive];
    if (!next.remove(time)) next.add(time);
    next.sort();
    if (!await storage.setStringList('mirrorActive', next)) throw StateError('No se pudo guardar la hora espejo.');
    mirrorActive = List.unmodifiable(next);
    notifyListeners();
  }

  Set<int> get silvaCompleted {
    final ids = journey['silva_completed'];
    if (ids is List) return ids.whereType<int>().where((n) => n >= 1 && n <= 10).toSet();
    // Las versiones anteriores solo conservaban un contador secuencial.
    return {for (int i = 1; i <= journeyCount('silva').clamp(0, 10); i++) i};
  }

  Map<String, Object> silvaProgress(int session) {
    final ids = silvaCompleted..add(session);
    return {'silva': ids.length, 'silva_completed': ids.toList()..sort()};
  }

  Future<void> saveVisualScene(String text) async {
    await saveJourney({'silva_scene': text, 'silva_scene_at': DateTime.now().toIso8601String()});
  }

  String get silvaScene => (journey['silva_scene'] as String?) ?? 'Me siento junto a la ventana, abro mi cuaderno y escribo la primera idea del día.';

  int get practiceDayIndex {
    final now = DateTime.now();
    final start = DateTime.tryParse('${journey['first_practice_start']}') ?? now;
    DateTime date(DateTime value) =>
        DateTime.utc(value.year, value.month, value.day);
    return date(now).difference(date(start)).inDays.clamp(0, 100000) % 7;
  }

  int? get firstRunCheckinStep {
    final saved = journey['first_run_checkin_step'];
    return saved is int ? saved.clamp(0, 5) : null;
  }

  String get checkinMood => (journey['checkin_mood'] as String?) ?? 'Calma';
  String get moodLabel => (journey['mood'] as String?) ?? checkinMood;
  String get checkinEnergy => (journey['checkin_energy'] as String?) ?? 'Variable';
  List<String> get checkinPatterns {
    final raw = journey['checkin_patterns'];
    if (raw is List) return raw.whereType<String>().toList();
    return const ['Pensamientos acelerados', 'Dificultad de foco'];
  }
  String get checkinSupport => (journey['checkin_support'] as String?) ?? 'Recuperar el enfoque';
  int get checkinMinutes => (journey['checkin_minutes'] as int?) ?? 8;
  String get checkinMoment => (journey['checkin_moment'] as String?) ?? 'Al despertar';

  Future<void> saveCheckin(Map<String, dynamic> values) => saveJourney(values);

  String? diaryNote(int day) {
    final notes = journey['deja_notes'];
    if (notes is Map && notes['$day'] is String) return notes['$day'] as String;
    return null;
  }

  Future<void> saveDiaryNote(int day, String? note, {bool finishPractice = false}) async {
    final updates = <String, dynamic>{
      if (finishPractice && journeyCount('deja') == day) 'deja': day + 1,
    };
    if (note != null) {
      final notes = journey['deja_notes'] is Map
          ? Map<String, dynamic>.from(journey['deja_notes'] as Map)
          : <String, dynamic>{};
      final trimmed = note.trim();
      if (trimmed.isEmpty) {
        notes.remove('$day');
      } else {
        notes['$day'] = trimmed;
      }
      updates['deja_notes'] = notes;
    }
    if (updates.isNotEmpty) await saveJourney(updates);
  }
}
