import 'package:beeact_mobile/core/network/api_client.dart';
import 'package:beeact_mobile/features/maps/data/models/apiary_map_point.dart';
import 'package:beeact_mobile/features/varroa/data/models/varroa_map_point.dart';

class MapRepository {
  MapRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<ApiaryMapPoint>> getApiaryMap() async {
    final response = await _apiClient.getList('/api/v1/map/apiaries');
    return response
        .map((item) => ApiaryMapPoint.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<VarroaMapPoint>> getVarroaMap() async {
    final response = await _apiClient.getList('/api/v1/map/varroa');
    return response
        .map((item) => VarroaMapPoint.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
