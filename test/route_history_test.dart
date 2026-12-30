import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:outdoor_adventure/model/activity_record_model.dart';
import 'package:outdoor_adventure/repo/activity_repo.dart';
import 'package:outdoor_adventure/view/route_history_screen.dart';
import 'package:outdoor_adventure/viewmodel/history_view_model.dart';

class _FakeRepo implements ActivityRepo {
  Future<List<ActivityRecordModel>> Function(String userId) answer;
  _FakeRepo(this.answer);

  @override
  Future<void> saveActivity(ActivityRecordModel record) async {}

  @override
  Future<List<ActivityRecordModel>> getActivities(String userId) =>
      answer(userId);
}

ActivityRecordModel _record(String id, DateTime start) => ActivityRecordModel(
      id: id,
      userId: 'u1',
      type: 'hike',
      startTime: start,
      endTime: start.add(const Duration(hours: 1)),
      distanceKm: 5,
      durationSeconds: 3600,
      elevationGainM: 100,
      avgSpeedKmh: 5,
      maxSpeedKmh: 6,
    );

Widget _app(_FakeRepo repo) => ChangeNotifierProvider(
      create: (_) => HistoryViewModel(repo: repo),
      child: MaterialApp(home: RouteHistoryScreen(currentUserId: () => 'u1')),
    );

void main() {
  testWidgets('shows a spinner, then the empty state', (tester) async {
    final answer = Completer<List<ActivityRecordModel>>();
    await tester.pumpWidget(_app(_FakeRepo((_) => answer.future)));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    answer.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('No activities yet'), findsOneWidget);
    expect(find.textContaining('first adventure'), findsOneWidget);
  });

  testWidgets('shows an error and recovers on retry', (tester) async {
    final repo = _FakeRepo((_) async => throw Exception('offline'));
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not load'), findsOneWidget);
    expect(find.text('No activities yet'), findsNothing);

    repo.answer = (_) async => [_record('a', DateTime(2026, 12, 1))];
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('1 Dec 2026'), findsOneWidget);
  });

  test('sorts newest first', () async {
    final model = HistoryViewModel(
      repo: _FakeRepo((_) async => [
            _record('old', DateTime(2026, 1, 1)),
            _record('new', DateTime(2026, 6, 1)),
          ]),
    );
    await model.load('u1');
    expect(model.activities.map((a) => a.id), ['new', 'old']);
  });

  test('ignores a late answer for a previous user', () async {
    final first = Completer<List<ActivityRecordModel>>();
    final model = HistoryViewModel(
      repo: _FakeRepo(
          (id) => id == 'u1' ? first.future : Future.value(const [])),
    );
    final stale = model.load('u1');
    await model.load('u2');
    first.complete([_record('a', DateTime(2026, 1, 1))]);
    await stale;
    expect(model.activities, isEmpty);
  });
}
