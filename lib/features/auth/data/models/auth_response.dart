import 'package:beeact_mobile/features/auth/data/models/token_pair.dart';
import 'package:beeact_mobile/features/auth/data/models/user_profile.dart';

class AuthResponse {
  const AuthResponse({
    required this.user,
    required this.tokens,
  });

  final UserProfile user;
  final TokenPair tokens;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
      tokens: TokenPair.fromJson(json['tokens'] as Map<String, dynamic>),
    );
  }
}
