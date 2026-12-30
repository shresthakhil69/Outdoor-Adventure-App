import 'package:url_launcher/url_launcher.dart';

typedef UrlOpener = Future<bool> Function(Uri uri, {LaunchMode mode});

/// Opens Google Maps (app or browser) with directions to a point.
/// Returns false if nothing could be opened. Never throws.
Future<bool> openDirections(double lat, double lng,
    {UrlOpener opener = launchUrl}) async {
  final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving');
  try {
    return await opener(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
