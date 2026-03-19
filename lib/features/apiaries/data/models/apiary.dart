class Apiary {
  const Apiary({
    required this.id,
    required this.userId,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.notes,
  });

  final int id;
  final int userId;
  final String name;
  final double latitude;
  final double longitude;
  final String? notes;

  factory Apiary.fromJson(Map<String, dynamic> json) {
    return Apiary(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      name: json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      notes: json['notes'] as String?,
    );
  }
}
