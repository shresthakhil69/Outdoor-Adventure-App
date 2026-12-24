import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../repo/share_repo.dart';

String shareLink(String id) =>
    'https://yak-and-trail.web.app/share.html?id=$id';

class ShareViewModel extends ChangeNotifier {
  final repo = ShareRepo();
  StreamSubscription<Position>? _positions;
  StreamSubscription<User?>? _auth;

  String? liveId;
  bool busy = false;
  String? error;

  bool get isLive => liveId != null;

  Future<void> start() async {
    if (busy || isLive) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw 'Log in to share your location.';
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw 'Turn on location (GPS) and try again.';
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw 'Allow location access in your phone settings.';
      }
      final here = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(timeLimit: Duration(seconds: 30)),
      );
      liveId = await repo.create({
        'ownerId': user.uid,
        'ownerName': user.displayName ?? 'A Yak & Trail user',
        'type': 'live',
        'lat': here.latitude,
        'lng': here.longitude,
      });
      _positions = Geolocator.getPositionStream(locationSettings: _settings())
          .listen(
        (p) => repo.move(liveId!, p.latitude, p.longitude).ignore(),
        onError: (_) {
          error = 'Location stopped updating. Check GPS, then restart sharing.';
          notifyListeners();
        },
      );
      _auth = FirebaseAuth.instance.authStateChanges().listen((u) {
        if (u == null) _cancel();
      });
    } catch (e) {
      error = e is String ? e : 'Could not start sharing. Check your internet.';
    }
    busy = false;
    notifyListeners();
  }

  /// Low battery use: medium accuracy, and only after moving 50 m.
  LocationSettings _settings() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.medium,
        distanceFilter: 50,
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'Sharing your live location',
          notificationText: 'Open Yak & Trail to stop sharing.',
          enableWakeLock: true,
        ),
      );
    }
    return AppleSettings(
      accuracy: LocationAccuracy.medium,
      distanceFilter: 50,
      allowBackgroundLocationUpdates: true,
      showBackgroundLocationIndicator: true,
    );
  }

  void _cancel() {
    _positions?.cancel();
    _auth?.cancel();
    liveId = null;
    notifyListeners();
  }

  /// Stops any share: live or route.
  Future<void> stop(String id) async {
    if (id == liveId) _cancel();
    error = null;
    try {
      await repo.stop(id);
    } catch (_) {
      error = 'You seem offline. The link stops once you reconnect.';
    }
    notifyListeners();
  }
}
