class Inspection {
  const Inspection({
    required this.id,
    required this.hiveId,
    required this.date,
    required this.queenSeen,
    required this.broodFrames,
    required this.honeyFrames,
    required this.pollenFrames,
    this.temperament,
    this.notes,
  });

  final int id;
  final int hiveId;
  final DateTime date;
  final bool queenSeen;
  final int broodFrames;
  final int honeyFrames;
  final int pollenFrames;
  final String? temperament;
  final String? notes;

  factory Inspection.fromJson(Map<String, dynamic> json) {
    return Inspection(
      id: json['id'] as int,
      hiveId: json['hive_id'] as int,
      date: DateTime.parse(json['date'] as String),
      queenSeen: json['queen_seen'] as bool? ?? false,
      broodFrames: json['brood_frames'] as int? ?? 0,
      honeyFrames: json['honey_frames'] as int? ?? 0,
      pollenFrames: json['pollen_frames'] as int? ?? 0,
      temperament: json['temperament'] as String?,
      notes: json['notes'] as String?,
    );
  }
}
