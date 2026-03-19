class Hive {
  const Hive({
    required this.id,
    required this.apiaryId,
    required this.name,
    required this.hiveType,
    required this.status,
    this.queenYear,
  });

  final int id;
  final int apiaryId;
  final String name;
  final String hiveType;
  final int? queenYear;
  final String status;

  factory Hive.fromJson(Map<String, dynamic> json) {
    return Hive(
      id: json['id'] as int,
      apiaryId: json['apiary_id'] as int,
      name: json['name'] as String,
      hiveType: json['hive_type'] as String,
      queenYear: json['queen_year'] as int?,
      status: json['status'] as String,
    );
  }
}
