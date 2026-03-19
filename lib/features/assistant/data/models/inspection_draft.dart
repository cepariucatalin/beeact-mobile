class InspectionDraft {
  const InspectionDraft({
    required this.queenSeen,
    required this.broodFrames,
    required this.honeyFrames,
    required this.pollenFrames,
    required this.summary,
    required this.source,
    this.temperament,
    this.notes,
  });

  final bool queenSeen;
  final int broodFrames;
  final int honeyFrames;
  final int pollenFrames;
  final String? temperament;
  final String? notes;
  final String summary;
  final String source;

  factory InspectionDraft.fromJson(Map<String, dynamic> json) {
    return InspectionDraft(
      queenSeen: json['queen_seen'] as bool? ?? false,
      broodFrames: json['brood_frames'] as int? ?? 0,
      honeyFrames: json['honey_frames'] as int? ?? 0,
      pollenFrames: json['pollen_frames'] as int? ?? 0,
      temperament: json['temperament'] as String?,
      notes: json['notes'] as String?,
      summary: json['summary'] as String? ?? '',
      source: json['source'] as String? ?? 'heuristic',
    );
  }
}
