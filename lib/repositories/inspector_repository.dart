import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/utils/date_time_formatter.dart';
import '../models/route_day_summary.dart';

class InspectorRepository {
  InspectorRepository({required AppConfig config, required ApiClient apiClient})
      : _config = config,
        _apiClient = apiClient;

  final AppConfig _config;
  final ApiClient _apiClient;

  Future<RouteDaySummary> getDashboardSummary() async {
    final json = await _apiClient.getJson(
      _config.apiUri(_config.dashboardEndpoint),
    );
    return RouteDaySummary.fromJson(json);
  }

  Future<RouteDaySummary> getRouteByDate(DateTime date) async {
    final uri = _config.apiUri(_config.routeByDatePath(date));
    final monday = DateTime(date.year, date.month, date.day - (date.weekday - 1));
    final json = await _apiClient.getJson(
      uri.replace(
        queryParameters: <String, String>{
          ...uri.queryParameters,
          'week_start_date': DateTimeFormatter.isoDate(monday),
        },
      ),
    );
    return RouteDaySummary.fromJson(json);
  }
}
