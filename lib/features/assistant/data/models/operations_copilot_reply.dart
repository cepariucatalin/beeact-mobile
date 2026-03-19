class OperationsCopilotReply {
  const OperationsCopilotReply({
    required this.overview,
    required this.focusArea,
    required this.priorities,
    required this.rationale,
    required this.source,
  });

  final String overview;
  final String focusArea;
  final List<String> priorities;
  final String rationale;
  final String source;

  factory OperationsCopilotReply.fromJson(Map<String, dynamic> json) {
    return OperationsCopilotReply(
      overview: json['overview'] as String? ?? '',
      focusArea: json['focus_area'] as String? ?? '',
      priorities: (json['priorities'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      rationale: json['rationale'] as String? ?? '',
      source: json['source'] as String? ?? 'heuristic',
    );
  }
}
