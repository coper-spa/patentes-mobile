import 'package:intl/intl.dart';

class DateTimeFormatter {
  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');

  static String formatDateTime(DateTime dateTime) {
    return _dateTime.format(dateTime);
  }

  /// Fecha en el formato que espera la API: `2026-12-23`.
  static String isoDate(DateTime date) {
    return _isoDate.format(date);
  }
}
