class AssistantReply {
  const AssistantReply({
    required this.summary,
    required this.riskLevel,
    required this.nextAction,
    required this.rationale,
    required this.source,
  });

  final String summary;
  final String riskLevel;
  final String nextAction;
  final String rationale;
  final String source;

  factory AssistantReply.fromJson(Map<String, dynamic> json) {
    return AssistantReply(
      summary: json['summary'] as String? ?? '',
      riskLevel: json['risk_level'] as String? ?? 'medium',
      nextAction: json['next_action'] as String? ?? '',
      rationale: json['rationale'] as String? ?? '',
      source: json['source'] as String? ?? 'heuristic',
    );
  }
}
