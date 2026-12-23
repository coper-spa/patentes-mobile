import 'dart:convert';

import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inspectores_municipales_app/core/network/api_client.dart';
import 'package:inspectores_municipales_app/models/inspection_visit.dart';
import 'package:inspectores_municipales_app/models/json_utils.dart';
import 'package:inspectores_municipales_app/models/route_day_summary.dart';

String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

void main() {
  group('json_utils', () {
    test('toDouble acepta coma decimal, texto y vacío', () {
      expect(toDouble('-33,59'), -33.59);
      expect(toDouble(' -70.69 '), -70.69);
      expect(toDouble(3), 3.0);
      expect(toDouble(''), isNull);
      expect(toDouble(null), isNull);
    });

    test('displayType prefiere la etiqueta y si no formatea el código', () {
      expect(displayType('Visita', 'x_y'), 'Visita');
      expect(displayType('', 'mgmt_visita_terreno'), 'Visita Terreno');
      expect(displayType('', ''), '');
    });

    test('extractRows encuentra la lista en las formas conocidas', () {
      final row = <String, dynamic>{'id': 1};
      for (final json in <Map<String, dynamic>>[
        {'data': [row]},
        {'data': {'data': [row]}},
        {'data': {'items': [row]}},
        {'rows': [row]},
        {'results': [row]},
      ]) {
        expect(extractRows(json), [row], reason: '$json');
      }
      expect(extractRows({'id': 1}), isNull);
    });

    test('tipo de gestión como objeto sin etiqueta no muestra el mapa crudo', () {
      final visit = InspectionVisit.fromJson({
        'management_type': {'id': 3},
        'visited_at': '2026-01-01',
      });
      expect(visit.managementType, '');
    });
  });

  group('RouteDaySummary.fromJson', () {
    test('toma el primer día desde hoy, cuenta completadas y elige la siguiente pendiente', () {
      final today = DateUtils.dateOnly(DateTime.now());
      final tomorrow = today.add(const Duration(days: 1));
      final yesterday = today.subtract(const Duration(days: 1));

      final summary = RouteDaySummary.fromJson({
        'data': [
          {'id': 'old', 'assigned_for_date': _iso(yesterday), 'sequence': 1},
          {'id': 'b', 'assigned_for_date': _iso(tomorrow), 'sequence': 2},
          {
            'id': 'a',
            'assigned_for_date': _iso(tomorrow),
            'sequence': 1,
            'status': 'completed',
            'assignment_status': 'completed',
          },
          {'id': 'sin-fecha', 'sequence': 3},
        ],
      });

      expect(summary.date, tomorrow);
      expect(summary.points.map((p) => p.id), ['a', 'b', 'sin-fecha']);
      expect(summary.completedPoints, 1);
      expect(summary.nextInspection?.id, 'b');
    });
  });

  group('ApiClient', () {
    ApiClient client(
      MockClient http, {
      Future<String?> Function()? refresh,
    }) =>
        ApiClient(
          httpClient: http,
          getAccessToken: () async => 'viejo',
          refreshAccessToken: refresh ?? () async => 'nuevo',
          isInspectorSession: () => true,
          getActiveInspectorGroupId: () => '7',
        );

    test('ante 401 refresca el token y reintenta una vez', () async {
      final tokens = <String?>[];
      final api = client(MockClient((request) async {
        tokens.add(request.headers['Authorization']);
        return tokens.length == 1
            ? http.Response('', 401)
            : http.Response(jsonEncode({'ok': true}), 200);
      }));

      expect(await api.getJson(Uri.parse('https://x.test/api/v1/me')), {'ok': true});
      expect(tokens, ['Bearer viejo', 'Bearer nuevo']);
    });

    test('sin token refrescado lanza sesión expirada', () async {
      final api = client(
        MockClient((_) async => http.Response('', 401)),
        refresh: () async => null,
      );
      expect(
        api.getJson(Uri.parse('https://x.test/api/v1/me')),
        throwsA(isA<Object>()),
      );
    });

    test('solo las rutas de asignaciones y gestiones llevan inspector_group_id', () async {
      final seen = <String, String?>{};
      final api = client(MockClient((request) async {
        seen[request.url.path] = request.url.queryParameters['inspector_group_id'];
        return http.Response('{}', 200);
      }));

      for (final path in <String>[
        '/api/v1/visit-assignments',
        '/api/v1/visit-assignments/5/',
        '/api/v1/visit-assignments/5/evidences',
        '/api/v1/contribuyentes/9/management-logs',
        '/api/v1/visit-states',
        '/api/v1/me',
      ]) {
        await api.getJson(Uri.parse('https://x.test$path'));
      }

      expect(seen, {
        '/api/v1/visit-assignments': '7',
        '/api/v1/visit-assignments/5/': '7',
        '/api/v1/visit-assignments/5/evidences': '7',
        '/api/v1/contribuyentes/9/management-logs': '7',
        '/api/v1/visit-states': null,
        '/api/v1/me': null,
      });
    });
  });
}
