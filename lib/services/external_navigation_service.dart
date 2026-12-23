import 'package:url_launcher/url_launcher.dart';

/// Abren la app de navegación con destino en las coordenadas; false si no se pudo.
Future<bool> openWaze(double latitude, double longitude) =>
    _open('https://waze.com/ul?ll=$latitude,$longitude&navigate=yes');

Future<bool> openGoogleMaps(double latitude, double longitude) => _open(
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude',
    );

Future<bool> _open(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
