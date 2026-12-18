import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:outdoor_adventure/model/offline_progress.dart';
import 'package:outdoor_adventure/model/trail_route.dart';
import 'package:outdoor_adventure/repo/offline_map_repo.dart';
import 'package:outdoor_adventure/viewmodel/offline_map_view_model.dart';

class _FakeRepo implements OfflineMapRepo {
  final events = StreamController<OfflineProgress>();
  final calls = <String>[];
  @override
  bool isAvailable = true;
  @override
  bool canDownload = true;

  @override
  Future<OfflinePlan> plan(TrailRoute r, TileLayer layer) async =>
      const OfflinePlan(10, 16, 10);

  @override
  Future<Stream<OfflineProgress>> download(
          TrailRoute r, OfflinePlan plan, TileLayer layer) async =>
      events.stream;

  @override
  Future<bool> isDownloaded(String trailId) async => false;
  @override
  Future<double> sizeMb(String trailId) async => 1.5;
  @override
  Future<int> tileCount(String trailId) async => 10;
  @override
  Future<void> markComplete(String trailId) async => calls.add('complete');
  @override
  Future<void> cancel(String trailId) async => calls.add('cancel');
  @override
  Future<void> delete(String trailId) async => calls.add('delete');
}

final _route =
    TrailRoute.fromPoints('t', const [LatLng(28, 84), LatLng(28.1, 84.1)]);

Future<void> _settle() => Future<void>.delayed(Duration.zero);

Future<OfflineMapViewModel> _started(_FakeRepo repo) async {
  final vm = OfflineMapViewModel(repo: repo);
  await vm.load('t');
  await vm.download(_route);
  return vm;
}

OfflineProgress _p(int saved, int failed) =>
    OfflineProgress(saved: saved, failed: failed, total: 10);

void main() {
  test('is downloaded only when every tile was saved', () async {
    final repo = _FakeRepo();
    final vm = await _started(repo);
    repo.events.add(_p(5, 0));
    await _settle();
    expect(vm.state, OfflineState.downloading);
    expect(vm.progress.percent, 50);

    repo.events.add(_p(10, 0));
    await repo.events.close();
    await _settle();

    expect(vm.state, OfflineState.downloaded);
    expect(repo.calls, ['complete']);
    expect(vm.tileCount, 10);
    expect(vm.sizeMb, 1.5);
  });

  test('failed tiles are never reported as a finished download', () async {
    for (final end in [_p(0, 10), _p(7, 3)]) {
      final repo = _FakeRepo();
      final vm = await _started(repo);
      repo.events.add(end);
      await repo.events.close();
      await _settle();

      expect(vm.state, OfflineState.failed);
      expect(repo.calls, isNot(contains('complete')));
      expect(vm.message, isNotEmpty);
    }
  });

  test('a full disk gets its own message', () async {
    final repo = _FakeRepo();
    final vm = await _started(repo);
    repo.events.addError(Exception('No space left on device'));
    await _settle();

    expect(vm.state, OfflineState.failed);
    expect(vm.message, OfflineMapViewModel.storageMessage);
  });

  test('cancelling stops the download and removes the partial map', () async {
    final repo = _FakeRepo();
    final vm = await _started(repo);
    await vm.cancel();

    expect(vm.state, OfflineState.notDownloaded);
    expect(repo.calls, ['cancel', 'delete']);
  });

  test('a downloaded map can be deleted', () async {
    final repo = _FakeRepo();
    final vm = await _started(repo);
    repo.events.add(_p(10, 0));
    await repo.events.close();
    await _settle();

    expect(await vm.delete(), isTrue);
    expect(vm.state, OfflineState.notDownloaded);
    expect(vm.sizeMb, 0);
  });

  test('explains why a download cannot start', () async {
    final vm = OfflineMapViewModel(repo: _FakeRepo()..canDownload = false);
    await vm.download(_route);

    expect(vm.state, OfflineState.notDownloaded);
    expect(vm.message, contains('MAPTILER_KEY'));
  });
}
