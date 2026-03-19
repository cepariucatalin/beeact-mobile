class VarroaMapPoint {
  const VarroaMapPoint({
    required this.latitude,
    required this.longitude,
    required this.varroaIntensity,
  });

  final double latitude;
  final double longitude;
  final double varroaIntensity;

  factory VarroaMapPoint.fromJson(Map<String, dynamic> json) {
    return VarroaMapPoint(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      varroaIntensity: (json['varroa_intensity'] as num).toDouble(),
    );
  }
}
