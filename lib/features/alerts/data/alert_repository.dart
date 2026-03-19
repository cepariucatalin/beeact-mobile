import 'package:beeact_mobile/core/network/api_client.dart';
import 'package:beeact_mobile/features/alerts/data/models/alert_item.dart';

class AlertRepository {
  AlertRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<AlertItem>> getAlerts() async {
    final response = await _apiClient.getList('/api/v1/alerts');
    return response
        .map((item) => AlertItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
