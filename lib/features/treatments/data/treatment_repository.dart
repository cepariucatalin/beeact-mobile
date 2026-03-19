import 'package:beeact_mobile/core/network/api_client.dart';
import 'package:beeact_mobile/core/utils/date_formatters.dart';
import 'package:beeact_mobile/features/treatments/data/models/treatment.dart';

class TreatmentRepository {
  TreatmentRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<Treatment>> getTreatments({required int hiveId}) async {
    final response = await _apiClient.getList('/api/v1/treatments/$hiveId');
    return response
        .map((item) => Treatment.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Treatment> createTreatment({
    required int hiveId,
    required String treatmentType,
    required String productName,
    required DateTime date,
    String? notes,
  }) async {
    final response = await _apiClient.postJson(
      '/api/v1/treatments',
      body: {
        'hive_id': hiveId,
        'treatment_type': treatmentType,
        'product_name': productName,
        'date': formatDate(date),
        'notes': notes,
      },
    );
    return Treatment.fromJson(response);
  }
}
