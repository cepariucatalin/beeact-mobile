import 'package:beeact_mobile/core/network/api_client.dart';
import 'package:beeact_mobile/features/apiaries/data/models/apiary.dart';

class ApiaryRepository {
  ApiaryRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<Apiary>> getApiaries() async {
    final response = await _apiClient.getList('/api/v1/apiaries');
    return response
        .map((item) => Apiary.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Apiary> createApiary({
    required String name,
    required double latitude,
    required double longitude,
    String? notes,
  }) async {
    final response = await _apiClient.postJson(
      '/api/v1/apiaries',
      body: {
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'notes': notes,
      },
    );
    return Apiary.fromJson(response);
  }
}
