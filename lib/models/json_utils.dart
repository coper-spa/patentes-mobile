// Lectura tolerante de JSON: la API no siempre entrega la misma forma.

Map<String, dynamic> asMap(Object? value) =>
    value is Map<String, dynamic> ? value : <String, dynamic>{};

/// `{"data": {...}}` -> `{...}`; cualquier otro objeto se devuelve tal cual.
Map<String, dynamic> unwrapData(Map<String, dynamic> json) {
  final data = json['data'];
  return data is Map<String, dynamic> ? data : json;
}

/// Lista de objetos, directa o envuelta en `{"data": [...]}`.
List<Map<String, dynamic>> mapList(Object? value) {
  final list = value is Map<String, dynamic> ? value['data'] : value;
  return list is List<dynamic>
      ? list.whereType<Map<String, dynamic>>().toList(growable: false)
      : <Map<String, dynamic>>[];
}

/// Filas de una respuesta paginada o de listado, o null si no hay ninguna lista.
List<Map<String, dynamic>>? extractRows(Map<String, dynamic> json) {
  final data = json['data'];
  final nested = asMap(data);
  for (final candidate in <Object?>[
    data,
    nested['data'],
    nested['items'],
    nested['rows'],
    json['items'],
    json['rows'],
    json['results'],
  ]) {
    if (candidate is List<dynamic>) {
      return candidate.whereType<Map<String, dynamic>>().toList(growable: false);
    }
  }
  return null;
}

String text(Object? value) => value?.toString() ?? '';

int? toInt(Object? value) {
  if (value is num) return value.toInt();
  return value == null ? null : int.tryParse(value.toString());
}

/// Acepta números, y texto con coma o punto decimal.
double? toDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value == null) return null;
  return double.tryParse(value.toString().trim().replaceAll(',', '.'));
}

String firstNonEmpty(List<Object?> candidates) {
  for (final value in candidates) {
    final asText = text(value).trim();
    if (asText.isNotEmpty) return asText;
  }
  return '';
}

/// Usa la etiqueta; si no hay, convierte el código (`mgmt_visita_terreno`) en `Visita Terreno`.
String displayType(String label, String code) {
  if (label.trim().isNotEmpty) return label.trim();
  final trimmedCode = code.trim();
  final normalized = trimmedCode
      .replaceAll(RegExp(r'^[a-z]+[\\._-]'), '')
      .replaceAll(RegExp(r'[_-]'), ' ')
      .trim();
  if (normalized.isEmpty) return trimmedCode;
  return normalized
      .split(RegExp(r'\s+'))
      .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
      .join(' ');
}
