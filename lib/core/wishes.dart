import 'preferences.dart';
import 'reminders.dart';

DateTime nextCommitment(DateTime now, int hour, int minute) {
  for (var day = now.day; day <= now.day + 2; day++) {
    final candidate = DateTime(now.year, now.month, day, hour, minute);
    if (candidate.hour == hour &&
        candidate.minute == minute &&
        candidate.isAfter(now)) {
      return candidate;
    }
  }
  throw ArgumentError('Elige una hora válida.');
}

DateTime? reminderDate(Map<String, dynamic> entry) =>
    DateTime.tryParse('${entry['remindAt']}')?.toLocal();

extension WishJournal on Preferences {
  List<Map<String, dynamic>> get wishes {
    final rows = journey['wish_entries'];
    return rows is List ? rows.whereType<Map<String, dynamic>>().toList() : [];
  }

  Map<String, dynamic>? wishById(int id) =>
      wishes.where((row) => row['id'] == id).firstOrNull;

  Future<void> addWish({
    required String topic,
    required String wish,
    required String step,
    DateTime? when,
  }) async {
    final id = firstWishId + journeyCount('wish_count');
    final row = <String, dynamic>{
      'id': id,
      'at': DateTime.now().toIso8601String(),
      'topic': topic,
      'wish': wish.trim(),
      'step': step.trim(),
      if (when != null) 'remindAt': when.toUtc().toIso8601String(),
    };
    if (when != null) {
      if (!when.isAfter(DateTime.now())) throw StateError('La hora ya pasó.');
      await reminders?.scheduleWish(id, when);
    }
    try {
      await saveJourney({
        'wish_count': id - firstWishId + 1,
        'wish_entries': [row, ...wishes],
      });
    } catch (_) {
      if (when != null) await reminders?.cancelWish(id);
      rethrow;
    }
  }

  Future<void> cancelWishReminder(int id) async {
    final row = wishById(id);
    if (row == null) return;
    final when = reminderDate(row);
    if (when == null) return;
    await reminders?.cancelWish(id);
    try {
      await saveJourney({
        'wish_entries': [
          for (final item in wishes)
            if (item['id'] == id) {...item}..remove('remindAt') else item,
        ],
      });
    } catch (_) {
      if (when.isAfter(DateTime.now())) await reminders?.scheduleWish(id, when);
      rethrow;
    }
  }
}
