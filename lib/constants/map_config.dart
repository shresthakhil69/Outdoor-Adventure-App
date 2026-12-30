/// Map tile settings.
/// Pass your MapTiler key when running:  flutter run --dart-define=MAPTILER_KEY=xxxx
/// Without a key the map still shows (OpenStreetMap, viewing only), but
/// offline downloads are disabled because OSM forbids bulk downloads.
class MapConfig {
  MapConfig._();

  static const maptilerKey = String.fromEnvironment('MAPTILER_KEY');
  static bool get hasKey => maptilerKey.isNotEmpty;

  static const userAgent = 'com.outdooradventure.outdoor_adventure';

  static String get tileUrl => hasKey
      ? 'https://api.maptiler.com/maps/outdoor-v2/256/{z}/{x}/{y}.png?key=$maptilerKey'
      : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
}
