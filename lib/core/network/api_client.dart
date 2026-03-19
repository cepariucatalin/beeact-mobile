import 'dart:convert';

import 'package:beeact_mobile/core/network/api_exception.dart';
import 'package:beeact_mobile/core/storage/token_storage.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenStorage tokenStorage,
    http.Client? httpClient,
  })  : _baseUrl = baseUrl,
        _tokenStorage = tokenStorage,
        _httpClient = httpClient ?? http.Client();

  final String _baseUrl;
  final TokenStorage _tokenStorage;
  final http.Client _httpClient;

  Future<Map<String, dynamic>> getJson(String path, {bool authenticated = true}) async {
    final response = await _httpClient.get(
      Uri.parse('$_baseUrl$path'),
      headers: await _buildHeaders(authenticated: authenticated),
    );
    return _decodeMap(response);
  }

  Future<List<dynamic>> getList(String path, {bool authenticated = true}) async {
    final response = await _httpClient.get(
      Uri.parse('$_baseUrl$path'),
      headers: await _buildHeaders(authenticated: authenticated),
    );
    return _decodeList(response);
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    required Map<String, dynamic> body,
    bool authenticated = true,
  }) async {
    final response = await _httpClient.post(
      Uri.parse('$_baseUrl$path'),
      headers: await _buildHeaders(authenticated: authenticated),
      body: jsonEncode(body),
    );
    return _decodeMap(response);
  }

  Future<Map<String, String>> _buildHeaders({required bool authenticated}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (authenticated) {
      final accessToken = await _tokenStorage.readAccessToken();
      if (accessToken != null && accessToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $accessToken';
      }
    }

    return headers;
  }

  Map<String, dynamic> _decodeMap(http.Response response) {
    final decoded = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 400) {
      throw ApiException(
        decoded['detail']?.toString() ?? 'Unexpected API error',
        statusCode: response.statusCode,
      );
    }

    return decoded;
  }

  List<dynamic> _decodeList(http.Response response) {
    final decoded =
        response.body.isEmpty ? <dynamic>[] : jsonDecode(response.body) as List<dynamic>;

    if (response.statusCode >= 400) {
      throw ApiException(
        'Unexpected API error',
        statusCode: response.statusCode,
      );
    }

    return decoded;
  }
}
