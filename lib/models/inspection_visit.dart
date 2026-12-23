import 'json_utils.dart';

class InspectionVisit {
  const InspectionVisit({
    required this.visitedAt,
    required this.managementType,
    required this.status,
    required this.comment,
  });

  final DateTime visitedAt;
  final String managementType;
  final String status;
  final String comment;

  factory InspectionVisit.fromJson(Map<String, dynamic> json) {
    final managementType = json['management_type'];
    final managementTypeMap = asMap(managementType);
    final arrearManagementType = asMap(json['arrear_management_type']);

    final typeLabel = firstNonEmpty(<Object?>[
      managementTypeMap['label'],
      managementTypeMap['name'],
      arrearManagementType['label'],
      arrearManagementType['name'],
      json['management_type_label'],
      json['management_type_name'],
    ]);
    final typeCode = firstNonEmpty(<Object?>[
      managementTypeMap['descriptor'],
      if (managementType is String) managementType,
      json['management_type_code'],
    ]);

    return InspectionVisit(
      visitedAt: DateTime.tryParse(
            (json['visited_at'] ??
                    json['managed_at'] ??
                    json['created_at'] ??
                    '')
                .toString(),
          ) ??
          DateTime.now(),
      managementType: displayType(typeLabel, typeCode),
      status: (json['status'] ?? json['management_status'] ?? '').toString(),
      comment: (json['comment'] ?? json['observation'] ?? '').toString(),
    );
  }
}
