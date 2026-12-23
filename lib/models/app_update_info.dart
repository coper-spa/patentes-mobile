enum AppUpdateType { required, optional, none }

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.updateType,
    this.targetUrl,
    this.title,
    this.message,
  });

  static const none = AppUpdateInfo(updateType: AppUpdateType.none);

  final AppUpdateType updateType;

  /// URL de instalación, o de descarga si no hay de instalación.
  final String? targetUrl;
  final String? title;
  final String? message;
}
