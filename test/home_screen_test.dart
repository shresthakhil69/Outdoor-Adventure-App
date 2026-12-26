import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outdoor_adventure/constants/sample_trails.dart';
import 'package:outdoor_adventure/model/marker_model.dart';
import 'package:outdoor_adventure/model/trail_model.dart';
import 'package:outdoor_adventure/repo/trail_repo.dart';
import 'package:outdoor_adventure/services/auth_service.dart';
import 'package:outdoor_adventure/view/home_screen.dart';
import 'package:outdoor_adventure/viewmodel/trail_view_model.dart';
import 'package:provider/provider.dart';

class _FakeRepo implements TrailRepo {
  @override
  Future<List<TrailModel>> getAllTrails() async => sampleTrails;

  @override
  Future<List<TrailModel>> getTrails() async => sampleTrails;

  @override
  Future<TrailModel?> getTrailById(String id) async => null;

  @override
  Future<List<MarkerModel>> getPointsOfInterest(String trailId) async => [];

  @override
  Future<void> seedTrails(List<TrailModel> trails) async {}
}

class _FakeUser extends Fake implements User {
  _FakeUser(this.displayName);

  @override
  final String? displayName;

  @override
  String? get email => null;
}

class _FakeAuth extends AuthService {
  _FakeAuth(this.name) : super(isWeb: false);
  final String? name;

  @override
  User? get currentUser => _FakeUser(name);
}

Widget _app(String? name) => MultiProvider(
  providers: [
    ChangeNotifierProvider(
        create: (_) => TrailViewModel(repo: _FakeRepo())),
  ],
  child: MaterialApp(home: HomeScreen(authService: _FakeAuth(name))),
);

void main() {
  testWidgets('greets the signed-in user by first name', (tester) async {
    await tester.pumpWidget(_app('Asha Gurung'));
    await tester.pumpAndSettle();
    expect(find.text('Namaste, Asha'), findsOneWidget);
  });

  testWidgets('falls back to Trekker without a name', (tester) async {
    await tester.pumpWidget(_app(null));
    await tester.pumpAndSettle();
    expect(find.text('Namaste, Trekker'), findsOneWidget);
  });

  testWidgets('renders the nearby trail card with its stats', (tester) async {
    await tester.pumpWidget(_app('Asha'));
    await tester.pumpAndSettle();
    final trail = sampleTrails.first;
    await tester.ensureVisible(find.text(trail.name));
    await tester.pumpAndSettle();

    // Trail cards are display-only now that TrailDetailScreen was removed.
    expect(find.text(trail.name), findsOneWidget);
    expect(find.text(trail.distanceLabel), findsAtLeastNWidgets(1));
    expect(find.text(trail.durationLabel), findsAtLeastNWidgets(1));
  });
}