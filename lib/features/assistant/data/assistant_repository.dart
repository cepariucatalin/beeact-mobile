import 'package:beeact_mobile/core/network/api_client.dart';
import 'package:beeact_mobile/features/assistant/data/models/assistant_reply.dart';
import 'package:beeact_mobile/features/assistant/data/models/inspection_draft.dart';
import 'package:beeact_mobile/features/assistant/data/models/operations_copilot_reply.dart';

class AssistantRepository {
  AssistantRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<AssistantReply> askHiveAssistant({
    required int hiveId,
    required String question,
    required String locale,
  }) async {
    final response = await _apiClient.postJson(
      '/api/v1/assistant/hive/$hiveId',
      body: {
        'question': question,
        'locale': locale,
      },
    );
    return AssistantReply.fromJson(response);
  }

  Future<OperationsCopilotReply> getOperationsCopilot({
    required String locale,
  }) async {
    final response = await _apiClient.postJson(
      '/api/v1/assistant/operations',
      body: {
        'locale': locale,
      },
    );
    return OperationsCopilotReply.fromJson(response);
  }

  Future<InspectionDraft> draftInspectionFromNotes({
    required int hiveId,
    required String notes,
    required String locale,
  }) async {
    final response = await _apiClient.postJson(
      '/api/v1/assistant/inspection-draft/hive/$hiveId',
      body: {
        'notes': notes,
        'locale': locale,
      },
    );
    return InspectionDraft.fromJson(response);
  }
}
