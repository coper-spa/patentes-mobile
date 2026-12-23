import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../core/config/app_config.dart';
import '../models/app_update_info.dart';

class AppUpdateService {
  AppUpdateService({required this.config, required this.httpClient});

  final AppConfig config;
  final http.Client httpClient;

  /// Ante cualquier falla (sin red, respuesta rara) asume que no hay actualización.
  Future<AppUpdateInfo> checkForUpdate() async {
    final platform = Platform.isAndroid
        ? 'android'
        : Platform.isIOS
            ? 'ios'
            : null;
    if (platform == null) {
      return AppUpdateInfo.none;
    }

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final endpoint = config.apiUri(config.versionCheckEndpoint);
      final uri = endpoint.replace(
        queryParameters: <String, String>{
          ...endpoint.queryParameters,
          'platform': platform,
          'app_version': packageInfo.version.trim(),
          'build_number': packageInfo.buildNumber.trim(),
        },
      );

      final response = await httpClient.get(
        uri,
        headers: const <String, String>{'Accept': 'application/json'},
      );
      final decoded = jsonDecode(response.body);
      if (response.statusCode < 200 ||
          response.statusCode > 299 ||
          decoded is! Map<String, dynamic>) {
        return AppUpdateInfo.none;
      }

      final payload = _platformPayload(decoded, platform);
      return AppUpdateInfo(
        updateType: _parseUpdateType(payload['update_type']),
        targetUrl: _toText(payload['install_url']) ?? _toText(payload['download_url']),
        title: _toText(payload['title']),
        message: _toText(payload['message']),
      );
    } catch (_) {
      return AppUpdateInfo.none;
    }
  }

  Map<String, dynamic> _platformPayload(
    Map<String, dynamic> root,
    String platform,
  ) {
    final direct = root[platform];
    if (direct is Map<String, dynamic>) {
      return direct;
    }

    final data = root['data'];
    if (data is Map<String, dynamic>) {
      final nestedByPlatform = data[platform];
      if (nestedByPlatform is Map<String, dynamic>) {
        return nestedByPlatform;
      }

      if (data['update_type'] != null) {
        return data;
      }
    }

    if (root['update_type'] != null) {
      return root;
    }

    return <String, dynamic>{};
  }

  AppUpdateType _parseUpdateType(Object? value) {
    final raw = (value ?? '').toString().trim().toLowerCase();
    switch (raw) {
      case 'required':
        return AppUpdateType.required;
      case 'optional':
        return AppUpdateType.optional;
      default:
        return AppUpdateType.none;
    }
  }

  String? _toText(Object? value) {
    final text = (value ?? '').toString().trim();
    return text.isEmpty ? null : text;
  }
}
