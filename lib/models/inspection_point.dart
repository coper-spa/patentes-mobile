import 'inspection_visit.dart';
import 'json_utils.dart';

class InspectionPoint {
  const InspectionPoint({
    required this.id,
    required this.patentArrearId,
    required this.visitableType,
    required this.visitableId,
    required this.contribuyenteId,
    required this.patentId,
    required this.sequence,
    required this.businessName,
    required this.address,
    required this.visitReasonLabel,
    required this.inspectionType,
    this.contribuyenteRut = '',
    this.patentRol = '',
    required this.status,
    required this.visitStateId,
    required this.visitStateName,
    required this.visitResultCode,
    required this.latitude,
    required this.longitude,
    required this.visitHistory,
  });

  final String id;
  final String patentArrearId;
  final String visitableType;
  final String visitableId;
  final String contribuyenteId;
  final String patentId;
  final int sequence;
  final String businessName;
  final String address;
  final String visitReasonLabel;
  final String inspectionType;
  final String contribuyenteRut;
  final String patentRol;
  final String status;
  final String visitStateId;
  final String visitStateName;
  final String visitResultCode;
  final double latitude;
  final double longitude;
  final List<InspectionVisit> visitHistory;

  factory InspectionPoint.fromJson(Map<String, dynamic> json) {
    final source = unwrapData(json);

    final history = mapList(source['visit_history'] ?? source['management_logs'])
        .map(InspectionVisit.fromJson)
        .toList(growable: false);

    final patentArrear = asMap(source['patent_arrear']);
    final patent = asMap(patentArrear['patent']);
    final patente = asMap(patentArrear['patente']);
    final geolocation = asMap(source['geolocation']);
    final patentGeolocation = asMap(patent['geolocation']);
    final patentLocation = asMap(patent['location']);
    final contribuyente = asMap(source['contribuyente']);
    final visitable = asMap(source['visitable']);
    final visitState = asMap(source['visit_state']);

    final coordinates = _extractCoordinates(
      source: source,
      geolocation: geolocation,
      patent: patent,
      patentGeolocation: patentGeolocation,
      patentLocation: patentLocation,
      patentArrear: patentArrear,
      contribuyente: contribuyente,
      visitable: visitable,
    );

    return InspectionPoint(
      id: source['id'].toString(),
      patentArrearId:
          (source['patent_arrear_id'] ?? patentArrear['id'] ?? '').toString(),
      visitableType: (source['visitable_type'] ?? '').toString(),
      visitableId: (source['visitable_id'] ?? '').toString(),
      contribuyenteId: text(
        source['contribuyente_id'] ??
            contribuyente['id'] ??
            ((source['visitable_type'] ?? '').toString().contains('Contribuyente')
                ? source['visitable_id']
                : null),
      ),
      patentId: text(
        source['patent_id'] ??
            patent['id'] ??
            ((source['visitable_type'] ?? '').toString().contains('Patent')
                ? source['visitable_id']
                : null),
      ),
      sequence: toInt(source['sequence']) ?? toInt(source['stop_order']) ?? 0,
      businessName: text(
        source['business_name'] ??
            source['patent_name'] ??
            source['name'] ??
            source['contribuyente_name'] ??
            patentArrear['patent_name'] ??
            patentArrear['debtor_name'] ??
            patent['business_name'] ??
            patent['name'] ??
            contribuyente['name'] ??
            visitable['name'],
      ),
      address: text(
        source['address'] ??
            source['visit_address_snapshot'] ??
            patentArrear['address'] ??
            patent['address'] ??
            contribuyente['address'] ??
            visitable['address'],
      ),
      visitReasonLabel: text(
        source['visit_reason_label'],
      ),
      inspectionType: text(
        source['visit_reason_label'] ??
            source['inspection_type'] ??
            patentArrear['patent_type'] ??
            patentArrear['tipo_patente'] ??
            patent['patent_type'] ??
            patent['tipo_patente'] ??
            patent['rol'] ??
            patent['type_name'] ??
            patent['type'] ??
            patente['patent_type'] ??
            patente['tipo_patente'] ??
            patente['rol'] ??
            source['visit_scope'] ??
            source['visit_source'],
      ),
      contribuyenteRut: text(contribuyente['rut'] ?? source['contribuyente_rut']),
      patentRol: text(
        patent['rol'] ??
            patente['rol'] ??
            source['patent_rol'] ??
            source['rol_patente'],
      ),
      status: text(
        source['status'] ??
            source['assignment_status'] ??
            patentArrear['current_status'],
      ),
      visitStateId: text(source['visit_state_id'] ?? visitState['id']),
      visitStateName: text(
        source['visit_state_name'] ??
        visitState['name'] ??
        visitState['label'] ??
        source['visit_result_code'],
      ),
      visitResultCode: text(source['visit_result_code']),
      latitude: coordinates.$1,
      longitude: coordinates.$2,
      visitHistory: history,
    );
  }

  static (double, double) _extractCoordinates({
    required Map<String, dynamic> source,
    required Map<String, dynamic> geolocation,
    required Map<String, dynamic> patent,
    required Map<String, dynamic> patentGeolocation,
    required Map<String, dynamic> patentLocation,
    required Map<String, dynamic> patentArrear,
    required Map<String, dynamic> contribuyente,
    required Map<String, dynamic> visitable,
  }) {
    final lat =
            toDouble(source['visit_latitude']) ??
        toDouble(source['latitude']) ??
        toDouble(source['lat']) ??
        toDouble(geolocation['lat']) ??
        toDouble(geolocation['latitude']) ??
        _extractLatFromCoordinates(geolocation['coordinates']) ??
        toDouble(contribuyente['latitude']) ??
        toDouble(contribuyente['lat']) ??
        toDouble(visitable['latitude']) ??
        toDouble(visitable['lat']) ??
        toDouble(patent['latitude']) ??
        toDouble(patent['lat']) ??
        toDouble(patentGeolocation['lat']) ??
        toDouble(patentGeolocation['latitude']) ??
        _extractLatFromCoordinates(patentGeolocation['coordinates']) ??
        toDouble(patentLocation['lat']) ??
        toDouble(patentLocation['latitude']) ??
        _extractLatFromCoordinates(patentLocation['coordinates']) ??
        toDouble(patentArrear['latitude']) ??
        0;

    final lng =
          toDouble(source['visit_longitude']) ??
        toDouble(source['longitude']) ??
        toDouble(source['lng']) ??
        toDouble(source['lon']) ??
        toDouble(geolocation['lng']) ??
        toDouble(geolocation['longitude']) ??
        toDouble(geolocation['lon']) ??
        _extractLngFromCoordinates(geolocation['coordinates']) ??
        toDouble(contribuyente['longitude']) ??
        toDouble(contribuyente['lng']) ??
        toDouble(contribuyente['lon']) ??
        toDouble(visitable['longitude']) ??
        toDouble(visitable['lng']) ??
        toDouble(visitable['lon']) ??
        toDouble(patent['longitude']) ??
        toDouble(patent['lng']) ??
        toDouble(patent['lon']) ??
        toDouble(patentGeolocation['lng']) ??
        toDouble(patentGeolocation['longitude']) ??
        _extractLngFromCoordinates(patentGeolocation['coordinates']) ??
        toDouble(patentLocation['lng']) ??
        toDouble(patentLocation['longitude']) ??
        _extractLngFromCoordinates(patentLocation['coordinates']) ??
        toDouble(patentArrear['longitude']) ??
        0;

    return (lat, lng);
  }

  static double? _extractLatFromCoordinates(Object? value) {
    if (value is List<dynamic> && value.length >= 2) {
      return toDouble(value[1]);
    }

    return null;
  }

  static double? _extractLngFromCoordinates(Object? value) {
    if (value is List<dynamic> && value.isNotEmpty) {
      return toDouble(value[0]);
    }

    return null;
  }
}
