import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'commitment.dart';
import 'reminders.dart';
import 'action_store.dart';

class Preferences extends ChangeNotifier {
  Preferences(this.storage, {ReminderScheduler? reminders})
    : reminders = reminders ?? LocalReminders(),
      actions = RealActionStore(storage) {
    actions.addListener(notifyListeners);
    welcomeSeen = storage.getBool('welcomeSeen') ?? false;
    intention = storage.getString('intention');
    language = storage.getString('language') ?? 'es';
    profileName = storage.getString('profileName') ?? '';
    minutes = storage.getInt('minutes') ?? 8;
    moment = storage.getString('moment');
    energy = storage.getString('energy');
    topics = List.unmodifiable(
      storage.getStringList('topics') ?? const <String>[],
    );
    final saved = storage.getString('journal');
    if (saved != null) {
      try {
        journal.addAll(
          (jsonDecode(saved) as List).map(
            (e) => JournalEntry.fromJson(e as Map<String, dynamic>),
          ),
        );
      } on FormatException {
        journalLoadFailed = true;
      } on TypeError {
        journalLoadFailed = true;
      }
    }
  }

  final SharedPreferences storage;
  final ReminderScheduler reminders;
  final RealActionStore actions;

  @override
  void dispose() {
    actions.removeListener(notifyListeners);
    actions.dispose();
    super.dispose();
  }

  bool welcomeSeen = false;
  String? intention;

  /// 'es' o 'pt'. Sólo afecta a los textos: los datos guardados no cambian.
  late String language;
  late String profileName;
  int minutes = 8;
  String? moment;
  String? energy;
  List<String> topics = const [];
  bool journalLoadFailed = false;
  final List<JournalEntry> journal = [];

  Future<void> saveProfileName(String value) async {
    final name = value.trim();
    if (!await storage.setString('profileName', name)) {
      throw StateError('No se pudo guardar el nombre.');
    }
    profileName = name;
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (!await storage.setString('language', code)) {
      throw StateError('No se pudo guardar el idioma.');
    }
    language = code;
    notifyListeners();
  }

  Future<void> finishWelcome() async {
    if (!await storage.setBool('welcomeSeen', true)) {
      throw StateError('No se pudo guardar la bienvenida.');
    }
    welcomeSeen = true;
    notifyListeners();
  }

  Future<void> personalize(String selected, int duration, String? time) async {
    final result = await Future.wait([
      storage.setString('intention', selected),
      storage.setInt('minutes', duration),
      if (time != null) storage.setString('moment', time),
    ]);
    if (result.any((saved) => !saved)) {
      throw StateError('No se pudieron guardar tus preferencias.');
    }
    intention = selected;
    minutes = duration;
    moment = time;
    notifyListeners();
  }

  Future<void> saveEnergy(String value) async {
    if (!await storage.setString('energy', value)) {
      throw StateError('No se pudo guardar el ajuste de energía.');
    }
    energy = value;
    notifyListeners();
  }

  Future<void> saveTopics(List<String> values) async {
    final selected = List<String>.unmodifiable(values.toSet());
    if (selected.length > 2) throw ArgumentError('Elige hasta dos temas.');
    if (!await storage.setStringList('topics', selected)) {
      throw StateError('No se pudieron guardar los temas.');
    }
    topics = selected;
    notifyListeners();
  }

  Future<void> saveEntry(JournalEntry entry) async {
    if (journalLoadFailed) {
      throw StateError('No se pudo leer el diario guardado.');
    }
    final next = [entry, ...journal.where((e) => e.id != entry.id)];
    await _writeJournal(next, 'No se pudo guardar tu nota.');
    journal
      ..clear()
      ..addAll(next);
    notifyListeners();
  }

  Future<void> _writeJournal(List<JournalEntry> next, String error) async {
    try {
      if (!await storage.setString(
        'journal',
        jsonEncode(next.map((entry) => entry.toJson()).toList()),
      )) {
        throw StateError(error);
      }
    } catch (_) {
      // The legacy preferences cache changes before the platform write completes.
      await storage.reload();
      rethrow;
    }
  }

  Future<JournalEntry> savePurpose(
    PurposeCommitment commitment, {
    required bool remind,
    JournalEntry? previous,
  }) async {
    if (journalLoadFailed) {
      throw StateError('No se pudo leer el diario guardado.');
    }
    if (commitment.action.trim().isEmpty ||
        !commitment.when.isAfter(DateTime.now())) {
      throw ArgumentError('Escribe una acción y elige un momento futuro.');
    }
    if (commitment.path == PurposePath.metaphysics &&
        ((commitment.belief?.trim().isEmpty ?? true) ||
            (commitment.intention?.trim().isEmpty ?? true))) {
      throw ArgumentError('Falta tu creencia o tu intención.');
    }
    if (commitment.path == PurposePath.ikigai &&
        !commitment.clues.any((clue) => clue.trim().isNotEmpty)) {
      throw ArgumentError('Escribe al menos una pista.');
    }
    final old = previous?.commitment;
    int? reminderId;
    if (remind) {
      if (!await reminders.requestPermission()) {
        throw StateError(
          'No hay permiso para el recordatorio. Puedes guardar sin activarlo.',
        );
      }
      reminderId = old?.reminderId;
      while (reminderId == null) {
        final candidate = Random.secure().nextInt(0x7fffffff);
        if (!journal.any((e) => e.commitment?.reminderId == candidate)) {
          reminderId = candidate;
        }
      }
    }
    final now = DateTime.now();
    final entry = JournalEntry(
      id: previous?.id ?? '${now.microsecondsSinceEpoch}',
      practice: '${commitment.label} · Mi compromiso',
      note: '',
      createdAt: previous?.createdAt ?? now,
      commitment: commitment.withReminder(reminderId),
    );
    try {
      if (reminderId != null) {
        await reminders.schedule(reminderId, commitment.when);
      }
      if (!remind && old?.reminderId != null) {
        await reminders.cancel(old!.reminderId!);
      }
      await saveEntry(entry);
    } catch (_) {
      if (reminderId != null && reminderId != old?.reminderId) {
        await reminders.cancel(reminderId);
      }
      if (old?.reminderId != null && old!.when.isAfter(DateTime.now())) {
        await reminders.schedule(old.reminderId!, old.when);
      }
      rethrow;
    }
    return entry;
  }

  Future<void> deleteEntry(JournalEntry entry) async {
    final next = journal.where((e) => e.id != entry.id).toList();
    final reminder = entry.commitment?.reminderId;
    if (reminder != null) await reminders.cancel(reminder);
    try {
      await _writeJournal(next, 'No se pudo eliminar tu nota.');
    } catch (_) {
      if (reminder != null && entry.commitment!.when.isAfter(DateTime.now())) {
        await reminders.schedule(reminder, entry.commitment!.when);
      }
      rethrow;
    }
    journal.removeWhere((e) => e.id == entry.id);
    notifyListeners();
  }
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.practice,
    required this.note,
    required this.createdAt,
    this.feeling,
    this.commitment,
    this.task = false,
    this.due,
    this.done = false,
  });

  factory JournalEntry.fromJson(Map<String, dynamic> value) => JournalEntry(
    id: value['id'] as String,
    practice: value['practice'] as String,
    note: value['note'] as String,
    createdAt: DateTime.parse(value['createdAt'] as String),
    feeling: value['feeling'] as String?,
    task: value['task'] == true,
    done: value['done'] == true,
    due: value['due'] == null ? null : DateTime.parse(value['due'] as String),
    commitment: value['commitment'] == null
        ? null
        : PurposeCommitment.fromJson(
            value['commitment'] as Map<String, dynamic>,
          ),
  );

  final String id;
  final String practice;
  final String note;
  final DateTime createdAt;
  final String? feeling;
  final PurposeCommitment? commitment;
  final bool task, done;
  final DateTime? due;

  Map<String, dynamic> toJson() => {
    'id': id,
    'practice': practice,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
    'feeling': feeling,
    if (task) 'task': true,
    if (done) 'done': true,
    if (due != null) 'due': due!.toIso8601String(),
    if (commitment != null) 'commitment': commitment!.toJson(),
  };
}
