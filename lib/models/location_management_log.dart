import 'json_utils.dart';

class LocationManagementLog {
  const LocationManagementLog({
    required this.id,
    required this.managementStatus,
    required this.managementTypeName,
    required this.managementTypeCode,
    required this.observation,
    required this.managedAt,
    required this.inspectorName,
    required this.hasEvidence,
    required this.managementLatitude,
    required this.managementLongitude,
  });

  final String id;
  final String managementStatus;
  final String managementTypeName;
  final String managementTypeCode;
  final String observation;
  final DateTime managedAt;
  final String inspectorName;
  final bool hasEvidence;
  final double? managementLatitude;
  final double? managementLongitude;

  factory LocationManagementLog.fromJson(Map<String, dynamic> json) {
    final managementType = asMap(json['management_type']);
    final arrearManagementType = asMap(json['arrear_management_type']);
    final user = asMap(json['user']);

    final managementTypeName = firstNonEmpty(<Object?>[
      managementType['label'],
      managementType['name'],
      arrearManagementType['label'],
      arrearManagementType['name'],
      json['management_type_label'],
      json['management_type_name'],
      json['arrear_management_type_name'],
    ]);

    final managementTypeCode = firstNonEmpty(<Object?>[
      managementType['descriptor'],
      json['management_type_code'],
      if (json['management_type'] is String) json['management_type'],
    ]);

    return LocationManagementLog(
      id: (json['id'] ?? '').toString(),
      managementStatus: (json['management_status'] ?? json['status'] ?? '')
          .toString(),
      managementTypeName: displayType(managementTypeName, managementTypeCode),
      managementTypeCode: managementTypeCode,
      observation: (json['observation'] ?? json['comment'] ?? '').toString(),
      managedAt: DateTime.tryParse(
            (json['managed_at'] ?? json['visited_at'] ?? json['created_at'] ?? '')
                .toString(),
          ) ??
          DateTime.now(),
      inspectorName: (user['name'] ?? json['managed_by_name'] ?? '').toString(),
      hasEvidence: (json['has_evidence'] as bool?) ?? false,
      managementLatitude: toDouble(
        json['management_latitude'] ?? json['lat'] ?? json['latitude'],
      ),
      managementLongitude: toDouble(
        json['management_longitude'] ?? json['long'] ?? json['longitude'],
      ),
    );
  }
}
