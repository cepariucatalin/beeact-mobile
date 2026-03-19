class Treatment {
  const Treatment({
    required this.id,
    required this.hiveId,
    required this.treatmentType,
    required this.productName,
    required this.date,
    this.notes,
  });

  final int id;
  final int hiveId;
  final String treatmentType;
  final String productName;
  final DateTime date;
  final String? notes;

  factory Treatment.fromJson(Map<String, dynamic> json) {
    return Treatment(
      id: json['id'] as int,
      hiveId: json['hive_id'] as int,
      treatmentType: json['treatment_type'] as String,
      productName: json['product_name'] as String,
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String?,
    );
  }
}
