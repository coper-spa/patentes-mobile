import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Día elegido en el calendario; su ruta se lee de `routeMapProvider(día)`.
final calendarDayProvider = StateProvider<DateTime>(
  (ref) => DateUtils.dateOnly(DateTime.now()),
);
