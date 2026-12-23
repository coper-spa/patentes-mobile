import 'package:flutter/material.dart' show DateUtils;

import 'inspection_point.dart';
import 'json_utils.dart';

class RouteDaySummary {
  const RouteDaySummary({
    required this.date,
    required this.hasRoute,
    required this.totalPoints,
    required this.completedPoints,
    required this.nextInspection,
    required this.points,
  });

  final DateTime date;
  final bool hasRoute;
  final int totalPoints;
  final int completedPoints;
  final InspectionPoint? nextInspection;
  final List<InspectionPoint> points;

  factory RouteDaySummary.fromJson(Map<String, dynamic> json) {
    final assignments =
        extractRows(json) ?? (json['id'] != null ? <Map<String, dynamic>>[json] : null);
    if (assignments != null) {
      return _fromVisitAssignments(assignments, json);
    }

    final points = mapList(json['points']).map(InspectionPoint.fromJson).toList();
    final next = json['next_inspection'];

    return RouteDaySummary(
      date: _parseDate(json['date']) ?? DateUtils.dateOnly(DateTime.now()),
      hasRoute: (json['has_route'] as bool?) ?? points.isNotEmpty,
      totalPoints: toInt(json['total_points']) ?? points.length,
      completedPoints: toInt(json['completed_points']) ?? 0,
      nextInspection:
          next is Map<String, dynamic> ? InspectionPoint.fromJson(next) : null,
      points: points,
    );
  }

  static RouteDaySummary _fromVisitAssignments(
    List<Map<String, dynamic>> assignments,
    Map<String, dynamic> source,
  ) {
    final startOfToday = DateUtils.dateOnly(DateTime.now());
    DateTime? dateOf(Map<String, dynamic> a) =>
        _parseDate(a['assigned_for_date'] ?? a['date']);

    final assignmentDates = assignments.map(dateOf).whereType<DateTime>().toList()
      ..sort();

    // Muestra el primer día con asignaciones desde hoy; si no hay, el más antiguo.
    final nextDate = assignmentDates.firstWhere(
      (date) => !date.isBefore(startOfToday),
      orElse: () =>
          assignmentDates.isNotEmpty ? assignmentDates.first : startOfToday,
    );

    // Las asignaciones sin fecha cuentan para el día mostrado.
    final ofDay = assignments.where((a) {
      final date = dateOf(a);
      return date == null || DateUtils.isSameDay(date, nextDate);
    }).toList();

    final points = ofDay.map(InspectionPoint.fromJson).toList()
      ..sort((a, b) => a.sequence.compareTo(b.sequence));

    final completedPoints = ofDay.where((a) {
      final status = text(a['assignment_status']).toLowerCase();
      return (a['visited_at'] ?? a['managed_at']) != null ||
          status == 'visited' ||
          status == 'done' ||
          status.contains('complet');
    }).length;

    const doneStatuses = <String>{'completed', 'visited', 'done'};
    final pending = points.where(
      (point) => !doneStatuses.contains(point.status.toLowerCase()),
    );

    return RouteDaySummary(
      date: _parseDate(source['date']) ?? nextDate,
      hasRoute: points.isNotEmpty,
      totalPoints: points.length,
      completedPoints: completedPoints,
      nextInspection: pending.isNotEmpty
          ? pending.first
          : (points.isNotEmpty ? points.first : null),
      points: points,
    );
  }

  static DateTime? _parseDate(Object? value) {
    final parsed = DateTime.tryParse(text(value));
    return parsed == null ? null : DateUtils.dateOnly(parsed);
  }
}
