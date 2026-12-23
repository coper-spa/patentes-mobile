import 'dart:convert';

import 'package:http/http.dart' as http;

import '../errors/app_exception.dart';

class ApiClient {
  ApiClient({
    required this.httpClient,
    required this.getAccessToken,
    required this.refreshAccessToken,
    required this.isInspectorSession,
    required this.getActiveInspectorGroupId,
  });

  final http.Client httpClient;
  final Future<String?> Function() getAccessToken;
  final Future<String?> Function() refreshAccessToken;
  final bool Function() isInspectorSession;
  final String? Function() getActiveInspectorGroupId;

  // Rutas que el backend filtra por grupo inspector (query param `inspector_group_id`).
  static final _groupScopedPath = RegExp(
    r'^/api/v1/(visit-assignments(/[^/]+(/evidences)?)?'
    r'|management-logs(/[^/]+)?'
    r'|contribuyentes/[^/]+/management-logs)$',
  );

  Future<Map<String, dynamic>> getJson(Uri uri) async {
    final resolvedUri = _withGroupQuery(uri);
    final response = await _sendAuthorized(
      (token) => httpClient.get(resolvedUri, headers: _headers(token)),
    );
    return _decodeJsonObject(response.body);
  }

  Future<Map<String, dynamic>> postJson(
    Uri uri,
    Map<String, dynamic> payload,
  ) async {
    final resolvedUri = _withGroupQuery(uri);
    final body = <String, dynamic>{...payload};
    if (isInspectorSession() && _path(uri) == '/api/v1/management-logs') {
      body.putIfAbsent('inspector_group_id', _requireActiveGroupId);
    }

    final response = await _sendAuthorized(
      (token) => httpClient.post(
        resolvedUri,
        headers: _headers(token),
        body: jsonEncode(body),
      ),
    );
    return _decodeJsonObject(response.body);
  }

  Future<Map<String, dynamic>> postMultipartFile(
    Uri uri, {
    required String fileField,
    required String filePath,
    Map<String, String>? fields,
  }) async {
    final resolvedUri = _withGroupQuery(uri);
    final response = await _sendAuthorized((token) async {
      // Un MultipartRequest no se puede reenviar: se arma uno nuevo en cada intento.
      final request = http.MultipartRequest('POST', resolvedUri)
        ..headers.addAll(_headers(token, json: false))
        ..fields.addAll(fields ?? const <String, String>{})
        ..files.add(await http.MultipartFile.fromPath(fileField, filePath));
      return http.Response.fromStream(await httpClient.send(request));
    });
    return _decodeJsonObject(response.body);
  }

  Uri _withGroupQuery(Uri uri) {
    if (!isInspectorSession() || !_groupScopedPath.hasMatch(_path(uri))) {
      return uri;
    }

    return uri.replace(
      queryParameters: <String, String>{
        'inspector_group_id': _requireActiveGroupId(),
        ...uri.queryParameters,
      },
    );
  }

  String _requireActiveGroupId() {
    final groupId = getActiveInspectorGroupId()?.trim();
    if (groupId == null || groupId.isEmpty) {
      throw const AppException(
        'Debes seleccionar un grupo inspector activo para continuar.',
      );
    }
    return groupId;
  }

  String _path(Uri uri) {
    final path = uri.path;
    return path.length > 1 && path.endsWith('/')
        ? path.substring(0, path.length - 1)
        : path;
  }

  /// Envía con el token vigente y, ante un 401, reintenta una vez con un token refrescado.
  Future<http.Response> _sendAuthorized(
    Future<http.Response> Function(String token) send,
  ) async {
    final token = await getAccessToken();
    if (token == null || token.isEmpty) {
      throw const AppException('No hay sesion activa.');
    }

    var response = await send(token);

    if (response.statusCode == 401) {
      final newToken = await refreshAccessToken();
      if (newToken == null || newToken.isEmpty) {
        throw const AppException(
          'Sesion expirada. Inicia sesion nuevamente.',
          statusCode: 401,
        );
      }

      response = await send(newToken);
    }

    if (response.statusCode < 200 || response.statusCode > 299) {
      throw AppException(
        'Error de API: ${response.body}',
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Map<String, String> _headers(String token, {bool json = true}) {
    return <String, String>{
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decodeJsonObject(String source) {
    if (source.trim().isEmpty) {
      return <String, dynamic>{};
    }

    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const AppException('Respuesta invalida del servidor.');
    }

    return decoded;
  }
}
