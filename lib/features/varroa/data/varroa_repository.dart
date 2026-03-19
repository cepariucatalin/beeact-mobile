import 'package:beeact_mobile/core/network/api_client.dart';
import 'package:beeact_mobile/core/utils/date_formatters.dart';
import 'package:beeact_mobile/features/varroa/data/models/varroa_map_point.dart';

class VarroaRepository {
  VarroaRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<void> createReport({
    required int apiaryId,
    required String method,
    required int mitesCount,
    required int sampleSize,
    required DateTime date,
    required double latitude,
    required double longitude,
  }) async {
    await _apiClient.postJson(
      '/api/v1/varroa/report',
      body: {
        'apiary_id': apiaryId,
        'method': method,
        'mites_count': mitesCount,
        'sample_size': sampleSize,
        'date': formatDate(date),
        'latitude': latitude,
        'longitude': longitude,
      },
    );
  }

  Future<List<VarroaMapPoint>> getVarroaMap() async {
    final response = await _apiClient.getList('/api/v1/varroa/map');
    return response
        .map((item) => VarroaMapPoint.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
