import 'package:beeact_mobile/core/network/api_client.dart';
import 'package:beeact_mobile/features/hives/data/models/hive.dart';

class HiveRepository {
  HiveRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<Hive>> getHives({int? apiaryId}) async {
    final path = apiaryId == null
        ? '/api/v1/hives'
        : '/api/v1/hives?apiary_id=$apiaryId';

    final response = await _apiClient.getList(path);
    return response
        .map((item) => Hive.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Hive> createHive({
    required int apiaryId,
    required String name,
    required String hiveType,
    required String status,
    int? queenYear,
  }) async {
    final response = await _apiClient.postJson(
      '/api/v1/hives',
      body: {
        'apiary_id': apiaryId,
        'name': name,
        'hive_type': hiveType,
        'queen_year': queenYear,
        'status': status,
      },
    );
    return Hive.fromJson(response);
  }
}
