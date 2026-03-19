class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.name,
    this.country,
    this.createdAt,
  });

  final int id;
  final String email;
  final String name;
  final String? country;
  final DateTime? createdAt;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as int,
      email: json['email'] as String,
      name: json['name'] as String,
      country: json['country'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );
  }
}
