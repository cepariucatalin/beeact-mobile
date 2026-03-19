class AlertItem {
  const AlertItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.severity,
    required this.createdAt,
    this.latitude,
    this.longitude,
  });

  final int id;
  final String type;
  final String title;
  final String description;
  final double? latitude;
  final double? longitude;
  final String severity;
  final DateTime createdAt;

  factory AlertItem.fromJson(Map<String, dynamic> json) {
    return AlertItem(
      id: json['id'] as int,
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      severity: json['severity'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
