import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/utils/date_time_formatter.dart';
import '../models/inspection_log_payload.dart';
import '../models/inspection_point.dart';
import '../models/json_utils.dart';
import '../models/location_management_log.dart';
import '../models/lookup_option.dart';

class InspectionLogRepository {
  InspectionLogRepository({required AppConfig config, required ApiClient apiClient})
      : _config = config,
        _apiClient = apiClient;

  final AppConfig _config;
  final ApiClient _apiClient;

  Future<InspectionPoint> getInspectionDetail(String inspectionId) async {
    final path = _config.inspectionDetailPath(inspectionId);
    final json = await _apiClient.getJson(_config.apiUri(path));
    return InspectionPoint.fromJson(unwrapData(json));
  }

  Future<List<LookupOption>> getManagementTypes() => _lookups(
        _config.managementTypesEndpoint,
        valueKeys: const <String>['id', 'value'],
        labelKeys: const <String>['name', 'label', 'description'],
      );

  Future<List<LookupOption>> getManagementStatuses() => _lookups(
        _config.managementStatusesEndpoint,
        valueKeys: const <String>['value', 'id'],
        labelKeys: const <String>['label', 'name'],
      );

  Future<List<LookupOption>> getVisitStates() => _lookups(
        _config.visitStatesEndpoint,
        valueKeys: const <String>['id', 'value'],
        labelKeys: const <String>['name', 'label'],
      );

  Future<void> submitLog(InspectionLogPayload payload) async {
    await _apiClient.postJson(
      _config.apiUri(_config.inspectionLogEndpoint),
      payload.toJson(),
    );
  }

  Future<void> uploadVisitEvidence({
    required String visitAssignmentId,
    required String filePath,
    String? notes,
    DateTime? capturedAt,
  }) async {
    await _apiClient.postMultipartFile(
      _config.apiUri('/api/v1/visit-assignments/$visitAssignmentId/evidences'),
      fileField: 'file',
      filePath: filePath,
      fields: <String, String>{
        if (capturedAt != null) 'captured_at': capturedAt.toUtc().toIso8601String(),
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
  }

  Future<List<LocationManagementLog>> getLocationManagementLogs({
    required String contribuyenteId,
    String? patentId,
    required DateTime dateFrom,
    required DateTime dateTo,
    int perPage = 20,
  }) async {
    if (contribuyenteId.trim().isEmpty) {
      return const <LocationManagementLog>[];
    }

    final path = _config.contribuyenteManagementLogsPath(contribuyenteId.trim());
    final uri = _config.apiUri(path).replace(
      queryParameters: <String, String>{
        'date_from': DateTimeFormatter.isoDate(dateFrom),
        'date_to': DateTimeFormatter.isoDate(dateTo),
        'per_page': '$perPage',
        if (patentId != null && patentId.trim().isNotEmpty)
          'patent_id': patentId.trim(),
      },
    );

    final json = await _apiClient.getJson(uri);
    return (extractRows(json) ?? const <Map<String, dynamic>>[])
        .map(LocationManagementLog.fromJson)
        .toList(growable: false);
  }

  /// Catálogos `{id|value, name|label}`; descarta las filas sin valor o sin etiqueta.
  Future<List<LookupOption>> _lookups(
    String endpoint, {
    required List<String> valueKeys,
    required List<String> labelKeys,
  }) async {
    final json = await _apiClient.getJson(_config.apiUri(endpoint));
    return (extractRows(json) ?? const <Map<String, dynamic>>[])
        .map(
          (row) => LookupOption(
            value: firstNonEmpty(valueKeys.map((k) => row[k]).toList()),
            label: firstNonEmpty(labelKeys.map((k) => row[k]).toList()),
          ),
        )
        .where((option) => option.value.isNotEmpty && option.label.isNotEmpty)
        .toList(growable: false);
  }
}
