enum ActionStatus {
  selected,
  inProgress,
  partial,
  completed,
  paused,
  discarded,
}

String localDay(DateTime time) {
  final d = time.toLocal();
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

class ActionEvent {
  const ActionEvent({required this.name, required this.at, required this.day});
  final String name;
  final DateTime at;
  final String day;
  Map<String, dynamic> toJson() => {
    'name': name,
    'at': at.toUtc().toIso8601String(),
    'localDay': day,
    'source': 'self_reported',
  };
  factory ActionEvent.fromJson(Map<String, dynamic> value) => ActionEvent(
    name: value['name'] as String,
    at: DateTime.parse(value['at'] as String),
    day: value['localDay'] as String,
  );
}

class RealAction {
  const RealAction({
    required this.id,
    required this.exerciseId,
    required this.title,
    required this.action,
    required this.criterion,
    required this.trigger,
    required this.minutes,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.events,
    this.reflection = '',
    this.version = 1,
  });
  final String id, exerciseId, title, action, criterion, trigger, reflection;
  final int minutes, version;
  final ActionStatus status;
  final DateTime createdAt, updatedAt;
  final List<ActionEvent> events;
  bool get active => [
    ActionStatus.selected,
    ActionStatus.inProgress,
    ActionStatus.partial,
  ].contains(status);
  String get statusLabel => switch (status) {
    ActionStatus.selected => 'Elegida',
    ActionStatus.inProgress => 'En curso',
    ActionStatus.partial => 'Avance parcial',
    ActionStatus.completed => 'Realizada',
    ActionStatus.paused => 'Para otro momento',
    ActionStatus.discarded => 'Descartada',
  };
  RealAction revise({
    String? title,
    String? action,
    String? criterion,
    String? trigger,
    int? minutes,
    ActionStatus? status,
    String? reflection,
    required DateTime at,
    required String event,
  }) => RealAction(
    id: id,
    exerciseId: exerciseId,
    title: title ?? this.title,
    action: action ?? this.action,
    criterion: criterion ?? this.criterion,
    trigger: trigger ?? this.trigger,
    minutes: minutes ?? this.minutes,
    status: status ?? this.status,
    createdAt: createdAt,
    updatedAt: at,
    reflection: reflection ?? this.reflection,
    version: version,
    events: [
      ...events,
      ActionEvent(name: event, at: at, day: localDay(at)),
    ],
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'exerciseId': exerciseId,
    'exerciseVersion': version,
    'title': title,
    'action': action,
    'criterion': criterion,
    'trigger': trigger,
    'minutes': minutes,
    'status': status.name,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'reflection': reflection,
    'events': events.map((e) => e.toJson()).toList(),
    'source': 'self_reported',
  };
  factory RealAction.fromJson(Map<String, dynamic> v) {
    final status = ActionStatus.values
        .where((s) => s.name == v['status'])
        .firstOrNull;
    if (status == null) {
      throw const FormatException('Estado de acción desconocido.');
    }
    return RealAction(
      id: v['id'] as String,
      exerciseId: v['exerciseId'] as String,
      title: v['title'] as String,
      action: v['action'] as String,
      criterion: v['criterion'] as String,
      trigger: v['trigger'] as String,
      minutes: v['minutes'] as int,
      status: status,
      createdAt: DateTime.parse(v['createdAt'] as String),
      updatedAt: DateTime.parse(v['updatedAt'] as String),
      reflection: v['reflection'] as String? ?? '',
      version: v['exerciseVersion'] as int,
      events: (v['events'] as List)
          .map((e) => ActionEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PracticeSession {
  const PracticeSession({
    required this.id,
    required this.practiceId,
    required this.completedAt,
    required this.day,
  });
  final String id, practiceId, day;
  final DateTime completedAt;
  Map<String, dynamic> toJson() => {
    'id': id,
    'practiceId': practiceId,
    'completedAt': completedAt.toUtc().toIso8601String(),
    'localDay': day,
  };
  factory PracticeSession.fromJson(Map<String, dynamic> v) => PracticeSession(
    id: v['id'] as String,
    practiceId: v['practiceId'] as String,
    completedAt: DateTime.parse(v['completedAt'] as String),
    day: v['localDay'] as String,
  );
}

class ActionExercise {
  const ActionExercise(
    this.id,
    this.title,
    this.description,
    this.action,
    this.criterion,
    this.minutes,
  );
  final String id, title, description, action, criterion;
  final int minutes;
}

const actionExercises = [
  ActionExercise(
    'recognize',
    'Reconocer lo que ya has hecho',
    'Una situación concreta puede recordarte una capacidad propia.',
    'Describir una situación que resolví y qué capacidad utilicé.',
    'Una nota con una situación, lo que hice y la capacidad que utilicé.',
    5,
  ),
  ActionExercise(
    'kindness',
    'Responderte con respeto',
    'La amabilidad también puede ser concreta.',
    'Reescribir una frase autocrítica como se la diría a alguien que aprecio.',
    'Una respuesta respetuosa y una corrección posible.',
    3,
  ),
  ActionExercise(
    'begin',
    'Empezar algo pequeño',
    'No hace falta terminarlo todo para comenzar.',
    'Abrir una tarea pendiente y escribir sus tres primeras ideas.',
    'Tres puntos iniciales escritos, aunque el proyecto siga abierto.',
    5,
  ),
  ActionExercise(
    'conversation',
    'Expresar una necesidad',
    'Prepárate con tus propias palabras, sin tener que enviar nada.',
    'Preparar dos frases: qué necesito y qué voy a proponer. Ensayarlas en voz alta.',
    'Las dos frases preparadas y un ensayo; hablar con la otra persona será otro paso.',
    5,
  ),
  ActionExercise(
    'learn',
    'Practicar una capacidad',
    'Dar atención a algo que te interesa aprender.',
    'Dedicar diez minutos a practicar una habilidad que quiero desarrollar.',
    'Una sesión de práctica que yo registre al terminar.',
    10,
  ),
  ActionExercise(
    'support',
    'Darte apoyo',
    'Cuidar una necesidad personal también es avanzar.',
    'Apartarme de mi tarea durante cinco minutos para una pausa elegida.',
    'La pausa realizada y reconocida por mí.',
    5,
  ),
  ActionExercise(
    'reflect',
    'Reconocer el recorrido',
    'Conserva lo que te sirve y ajusta lo que cambió.',
    'Revisar un paso que realicé y decidir qué continuar, ajustar o dejar.',
    'Una decisión propia sobre qué necesito ahora.',
    5,
  ),
];
