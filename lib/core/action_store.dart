import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'real_action.dart';

class RealActionStore extends ChangeNotifier {
  RealActionStore(this.storage) {
    final raw = storage.getString(key);
    if (raw == null) return;
    try {
      final value = jsonDecode(raw) as Map<String, dynamic>;
      if (value['version'] != 1) {
        throw const FormatException('Versión no compatible.');
      }
      final actions = (value['actions'] as List)
          .map((v) => RealAction.fromJson(v as Map<String, dynamic>))
          .toList();
      final sessions = (value['practiceSessions'] as List)
          .map((v) => PracticeSession.fromJson(v as Map<String, dynamic>))
          .toList();
      _actions.addAll(actions);
      _sessions.addAll(sessions);
    } on FormatException {
      loadFailed = true;
    } on TypeError {
      loadFailed = true;
    }
  }

  static const key = 'engagement.v1';
  final SharedPreferences storage;
  bool loadFailed = false;
  final _actions = <RealAction>[];
  final _sessions = <PracticeSession>[];
  final dismissedCheckIns = <String>{};
  void dismissCheckIn(String id) {
    if (dismissedCheckIns.add(id)) notifyListeners();
  }

  Future<void> _writes = Future.value();
  List<RealAction> get items => List.unmodifiable(_actions);
  List<PracticeSession> get sessions => List.unmodifiable(_sessions);
  RealAction? get active => _actions.where((a) => a.active).firstOrNull;
  RealAction? byId(String id) => _actions.where((a) => a.id == id).firstOrNull;

  Future<T> _serial<T>(Future<T> Function() operation) {
    final future = _writes.then((_) => operation());
    _writes = future.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return future;
  }

  Future<void> _persist(
    List<RealAction> actions,
    List<PracticeSession> sessions,
  ) async {
    final nextActions = List<RealAction>.of(actions);
    final nextSessions = List<PracticeSession>.of(sessions);
    if (loadFailed) {
      throw StateError(
        'No pudimos leer tu recorrido guardado. Tus datos se conservan.',
      );
    }
    try {
      final result = await storage.setString(
        key,
        jsonEncode({
          'version': 1,
          'owner': 'device',
          'actions': nextActions.map((a) => a.toJson()).toList(),
          'practiceSessions': nextSessions.map((s) => s.toJson()).toList(),
        }),
      );
      if (!result) {
        throw StateError('No pudimos guardar este paso. Tu texto sigue aquí.');
      }
    } catch (_) {
      await storage.reload();
      rethrow;
    }
    _actions
      ..clear()
      ..addAll(nextActions);
    _sessions
      ..clear()
      ..addAll(nextSessions);
    notifyListeners();
  }

  Future<RealAction> select({
    required ActionExercise exercise,
    required String action,
    required String criterion,
    required String trigger,
    required int minutes,
  }) => _serial(() async {
    if (active != null) {
      throw StateError(
        'Ya tienes un paso activo. Puedes retomarlo o dejarlo para otro momento antes de elegir otro.',
      );
    }
    if (action.trim().isEmpty ||
        criterion.trim().isEmpty ||
        minutes < 2 ||
        minutes > 10) {
      throw ArgumentError(
        'Define una acción, un criterio de finalización y un tiempo entre dos y diez minutos.',
      );
    }
    final now = DateTime.now();
    final item = RealAction(
      id: '${now.microsecondsSinceEpoch}',
      exerciseId: exercise.id,
      title: exercise.title,
      action: action.trim(),
      criterion: criterion.trim(),
      trigger: trigger.trim(),
      minutes: minutes,
      status: ActionStatus.selected,
      createdAt: now,
      updatedAt: now,
      events: [
        ActionEvent(name: 'real_action_selected', at: now, day: localDay(now)),
      ],
    );
    await _persist([item, ..._actions], _sessions);
    return item;
  });

  Future<RealAction> adjust(
    String id, {
    required String action,
    required String criterion,
    required String trigger,
    required int minutes,
  }) => _serial(() async {
    final current = byId(id);
    if (current == null) throw StateError('Este paso ya no está disponible.');
    if (!current.active && current.status != ActionStatus.paused) {
      throw StateError(
        'Este registro está cerrado. Puedes elegir un nuevo paso.',
      );
    }
    if (action.trim().isEmpty ||
        criterion.trim().isEmpty ||
        minutes < 2 ||
        minutes > 10) {
      throw ArgumentError('Completa tu acción y el criterio.');
    }
    if (active != null && active!.id != id) {
      throw StateError('Ya tienes otro paso activo.');
    }
    final updated = current.revise(
      action: action.trim(),
      criterion: criterion.trim(),
      trigger: trigger.trim(),
      minutes: minutes,
      status: current.status == ActionStatus.paused
          ? ActionStatus.selected
          : null,
      at: DateTime.now(),
      event: 'real_action_adjusted',
    );
    await _persist([updated, ..._actions.where((a) => a.id != id)], _sessions);
    return updated;
  });

  Future<RealAction> transition(
    String id,
    ActionStatus status, {
    String reflection = '',
  }) => _serial(() async {
    final current = byId(id);
    if (current == null) throw StateError('Este paso ya no está disponible.');
    if (current.status == status ||
        current.status == ActionStatus.completed ||
        current.status == ActionStatus.discarded) {
      return current;
    }
    if (status == ActionStatus.selected) {
      throw ArgumentError('Usa ajustar para retomar este paso.');
    }
    if (status == ActionStatus.inProgress &&
        active != null &&
        active!.id != id) {
      throw StateError('Ya tienes otro paso activo.');
    }
    final event = switch (status) {
      ActionStatus.inProgress => 'real_action_started',
      ActionStatus.partial => 'real_action_progress_reported',
      ActionStatus.completed => 'real_action_completion_reported',
      ActionStatus.paused => 'real_action_paused',
      ActionStatus.discarded => 'real_action_discarded',
      _ => throw ArgumentError('Estado no válido.'),
    };
    final updated = current.revise(
      status: status,
      reflection: reflection.trim(),
      at: DateTime.now(),
      event: event,
    );
    await _persist([updated, ..._actions.where((a) => a.id != id)], _sessions);
    return updated;
  });

  Future<void> completePractice(String sessionId, String practiceId) =>
      _serial(() async {
        if (_sessions.any((s) => s.id == sessionId)) return;
        final now = DateTime.now();
        await _persist(_actions, [
          PracticeSession(
            id: sessionId,
            practiceId: practiceId,
            completedAt: now,
            day: localDay(now),
          ),
          ..._sessions,
        ]);
      });

  Set<String> practiceDaysThisWeek(DateTime now) {
    final start = localDay(DateUtilsLocal.monday(now));
    final end = localDay(
      DateUtilsLocal.monday(now).add(const Duration(days: 6)),
    );
    return _sessions
        .map((s) => s.day)
        .where((day) => day.compareTo(start) >= 0 && day.compareTo(end) <= 0)
        .toSet();
  }

  List<RealAction> completedThisWeek(DateTime now) {
    final start = localDay(DateUtilsLocal.monday(now));
    final end = localDay(
      DateUtilsLocal.monday(now).add(const Duration(days: 6)),
    );
    return _actions
        .where(
          (a) => a.events.any(
            (e) =>
                e.name == 'real_action_completion_reported' &&
                e.day.compareTo(start) >= 0 &&
                e.day.compareTo(end) <= 0,
          ),
        )
        .toList();
  }
}

abstract final class DateUtilsLocal {
  static DateTime monday(DateTime time) {
    final d = time.toLocal();
    return DateTime(
      d.year,
      d.month,
      d.day,
    ).subtract(Duration(days: d.weekday - 1));
  }
}
