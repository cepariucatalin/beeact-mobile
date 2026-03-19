import 'package:beeact_mobile/core/network/api_client.dart';
import 'package:beeact_mobile/core/utils/date_formatters.dart';
import 'package:beeact_mobile/features/inspections/data/models/inspection.dart';

class InspectionRepository {
  InspectionRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<Inspection>> getInspections({required int hiveId}) async {
    final response = await _apiClient.getList('/api/v1/inspections/$hiveId');
    return response
        .map((item) => Inspection.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Inspection> createInspection({
    required int hiveId,
    required DateTime date,
    required bool queenSeen,
    required int broodFrames,
    required int honeyFrames,
    required int pollenFrames,
    String? temperament,
    String? notes,
  }) async {
    final response = await _apiClient.postJson(
      '/api/v1/inspections',
      body: {
        'hive_id': hiveId,
        'date': formatDate(date),
        'queen_seen': queenSeen,
        'brood_frames': broodFrames,
        'honey_frames': honeyFrames,
        'pollen_frames': pollenFrames,
        'temperament': temperament,
        'notes': notes,
      },
    );
    return Inspection.fromJson(response);
  }
}
