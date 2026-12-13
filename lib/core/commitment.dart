enum PurposePath { metaphysics, ikigai }

class PurposeCommitment {
  const PurposeCommitment({
    required this.path,
    required this.action,
    required this.when,
    this.belief,
    this.intention,
    this.clues = const [],
    this.reminderId,
  });

  final PurposePath path;
  final String action;
  final DateTime when;
  final String? belief;
  final String? intention;
  final List<String> clues;
  final int? reminderId;

  String get label => path == PurposePath.metaphysics ? 'Metafísica' : 'Ikigai';

  PurposeCommitment withReminder(int? id) => PurposeCommitment(
    path: path,
    action: action,
    when: when,
    belief: belief,
    intention: intention,
    clues: clues,
    reminderId: id,
  );

  Map<String, dynamic> toJson() => {
    'path': path.name,
    'action': action,
    'when': when.toUtc().toIso8601String(),
    'belief': belief,
    'intention': intention,
    'clues': clues,
    'reminderId': reminderId,
  };

  factory PurposeCommitment.fromJson(Map<String, dynamic> value) {
    final path = PurposePath.values
        .where((p) => p.name == value['path'])
        .firstOrNull;
    if (path == null) throw const FormatException('Recorrido desconocido.');
    return PurposeCommitment(
      path: path,
      action: value['action'] as String,
      when: DateTime.parse(value['when'] as String).toLocal(),
      belief: value['belief'] as String?,
      intention: value['intention'] as String?,
      clues: (value['clues'] as List).cast<String>(),
      reminderId: value['reminderId'] as int?,
    );
  }
}
