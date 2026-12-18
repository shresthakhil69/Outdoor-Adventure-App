import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../repo/favorite_stream_repo.dart';

/// Favorite state of one trail, for the heart on the trail details screen.
class TrailFavoriteViewModel extends ChangeNotifier {
  final FavoriteStreamRepo _repo;
  final String? Function() _uid;

  /// How long to wait for the server before assuming the phone is offline.
  final Duration syncTimeout;

  TrailFavoriteViewModel({
    FavoriteStreamRepo? repo,
    String? Function()? uid,
    this.syncTimeout = const Duration(seconds: 3),
  })  : _repo = repo ?? FavoriteStreamRepo(),
        _uid = uid ?? _signedInUid;

  static String? _signedInUid() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null; // Firebase is not available
    }
  }

  String? _trailId;
  Stream<bool>? _stream;
  String? _error;
  bool _disposed = false;

  /// Live state for a StreamBuilder. Null when nobody is logged in.
  Stream<bool>? get isFavoriteStream => _stream;

  /// Set when favorites could not be read or a late save was rejected.
  String? get error => _error;

  void watch(String trailId) {
    _trailId = trailId;
    final uid = _uid();
    if (uid == null) return;
    _stream = _repo.watchIsFavorite(uid, trailId).handleError((Object e) {
      debugPrint('Could not read favorite $trailId: $e');
      _report('Could not load your favorites.');
    });
  }

  /// Saves or removes the favorite and returns the message to show.
  Future<String> toggle(bool isFavorite) async {
    final uid = _uid();
    final trailId = _trailId;
    if (uid == null || trailId == null) return 'Log in to save favorites.';
    final save = !isFavorite;
    try {
      final write = _repo.setFavorite(uid, trailId, save);
      // Firestore only completes a write once the server has it. Offline,
      // that can take hours, although the phone has already stored it.
      var waiting = false;
      await write.timeout(syncTimeout, onTimeout: () {
        waiting = true;
        write.catchError((Object e) {
          debugPrint('Favorite $trailId was rejected: $e');
          _report('Your favorite could not be saved.');
        });
      });
      if (waiting) {
        return save
            ? 'Saved on this phone. It will sync when you are online.'
            : 'Removed on this phone. It will sync when you are online.';
      }
      return save ? 'Saved to favorites' : 'Removed from favorites';
    } catch (e) {
      debugPrint('Could not update favorite $trailId: $e');
      return 'Could not update favorites. Try again.';
    }
  }

  void _report(String message) {
    if (_disposed) return;
    _error = message;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
