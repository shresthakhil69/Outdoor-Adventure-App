import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outdoor_adventure/model/expedition_model.dart';
import 'package:outdoor_adventure/repo/favorite_stream_repo.dart';
import 'package:outdoor_adventure/view/expedition_detail_screen.dart';
import 'package:outdoor_adventure/viewmodel/trail_favorite_view_model.dart';

class _FakeRepo implements FavoriteStreamRepo {
  final saved = <String>{};
  final _changes = StreamController<void>.broadcast();

  /// Decides how a write ends. Null means it succeeds at once.
  Future<void> Function()? write;

  @override
  Stream<bool> watchIsFavorite(String uid, String trailId) async* {
    yield saved.contains('$uid/$trailId');
    yield* _changes.stream.map((_) => saved.contains('$uid/$trailId'));
  }

  @override
  Future<void> setFavorite(String uid, String trailId, bool favorite) {
    if (write != null) return write!();
    favorite ? saved.add('$uid/$trailId') : saved.remove('$uid/$trailId');
    _changes.add(null);
    return Future.value();
  }
}

class _BrokenRepo extends _FakeRepo {
  @override
  Stream<bool> watchIsFavorite(String uid, String trailId) =>
      Stream.error(Exception('permission-denied'));
}

TrailFavoriteViewModel _vm(FavoriteStreamRepo repo, {String? uid = 'u1'}) =>
    TrailFavoriteViewModel(
        repo: repo,
        uid: () => uid,
        syncTimeout: const Duration(milliseconds: 20))
      ..watch('langtang');

void main() {
  test('saves and removes under the signed-in user', () async {
    final repo = _FakeRepo();
    final vm = _vm(repo);

    expect(await vm.toggle(false), 'Saved to favorites');
    expect(repo.saved, {'u1/langtang'});
    expect(await vm.toggle(true), 'Removed from favorites');
    expect(repo.saved, isEmpty);
  });

  test('asks a signed-out user to log in', () async {
    final repo = _FakeRepo();
    final vm = _vm(repo, uid: null);

    expect(vm.isFavoriteStream, isNull);
    expect(await vm.toggle(false), 'Log in to save favorites.');
    expect(repo.saved, isEmpty);
  });

  test('reports a failed write', () async {
    final repo = _FakeRepo()..write = () async => throw Exception('denied');
    expect(await _vm(repo).toggle(false),
        'Could not update favorites. Try again.');
  });

  test('offline: confirms the local save, then reports a rejection', () async {
    final server = Completer<void>();
    final repo = _FakeRepo()..write = () => server.future;
    final vm = _vm(repo);

    expect(await vm.toggle(false), contains('sync when you are online'));
    server.completeError(Exception('denied'));
    await Future<void>.delayed(Duration.zero);
    expect(vm.error, 'Your favorite could not be saved.');
  });

  test('reports favorites that cannot be read', () async {
    final vm = _vm(_BrokenRepo());
    await vm.isFavoriteStream!.drain<void>();
    expect(vm.error, 'Could not load your favorites.');
  });

  testWidgets('heart follows the stored favorite, also after reopening',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _FakeRepo();
    Widget screen() => MaterialApp(
          home: ExpeditionDetailScreen(
            expedition: ExpeditionData.langtang,
            createFavorites: () =>
                TrailFavoriteViewModel(repo: repo, uid: () => 'u1'),
          ),
        );

    await tester.pumpWidget(screen());
    await tester.pump();
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();
    await tester.pump();
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    await tester.pumpWidget(const SizedBox()); // close, then open again
    await tester.pumpWidget(screen());
    await tester.pump();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });
}
