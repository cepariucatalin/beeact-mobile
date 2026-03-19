import 'package:beeact_mobile/core/network/api_client.dart';
import 'package:beeact_mobile/core/storage/token_storage.dart';
import 'package:beeact_mobile/features/auth/data/models/auth_response.dart';
import 'package:beeact_mobile/features/auth/data/models/user_profile.dart';

class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  })  : _apiClient = apiClient,
        _tokenStorage = tokenStorage;

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.postJson(
      '/api/v1/auth/login',
      body: {
        'email': email,
        'password': password,
      },
      authenticated: false,
    );
    final authResponse = AuthResponse.fromJson(response);
    await _persistTokens(authResponse);
    return authResponse;
  }

  Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
    String? country,
  }) async {
    final response = await _apiClient.postJson(
      '/api/v1/auth/register',
      body: {
        'email': email,
        'password': password,
        'name': name,
        'country': country,
      },
      authenticated: false,
    );
    final authResponse = AuthResponse.fromJson(response);
    await _persistTokens(authResponse);
    return authResponse;
  }

  Future<UserProfile?> restoreSession() async {
    final accessToken = await _tokenStorage.readAccessToken();
    if (accessToken == null || accessToken.isEmpty) {
      return null;
    }

    final response = await _apiClient.getJson('/api/v1/auth/me');
    return UserProfile.fromJson(response);
  }

  Future<void> logout() => _tokenStorage.clear();

  Future<void> _persistTokens(AuthResponse authResponse) {
    return _tokenStorage.saveTokens(
      accessToken: authResponse.tokens.accessToken,
      refreshToken: authResponse.tokens.refreshToken,
    );
  }
}
