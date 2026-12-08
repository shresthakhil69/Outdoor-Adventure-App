import 'package:flutter/material.dart';
import 'favorite_view_model.dart';
import 'trail_view_model.dart';
import 'trip_view_model.dart';

class AppViewModels extends StatefulWidget {
  final Widget child;
  final TrailViewModel? trailViewModel;
  final FavoriteViewModel? favoriteViewModel;
  final TripViewModel? tripViewModel;

  const AppViewModels({
    super.key,
    required this.child,
    this.trailViewModel,
    this.favoriteViewModel,
    this.tripViewModel,
  });

  static _AppViewModelsScope _of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<_AppViewModelsScope>();
    assert(scope != null, 'No AppViewModels scope found in context');
    return scope!;
  }

  static TrailViewModel trail(BuildContext context) =>
      _of(context).trailViewModel;
  static FavoriteViewModel favorite(BuildContext context) =>
      _of(context).favoriteViewModel;
  static TripViewModel trip(BuildContext context) => _of(context).tripViewModel;

  @override
  State<AppViewModels> createState() => _AppViewModelsState();
}

class _AppViewModelsState extends State<AppViewModels> {
  late final TrailViewModel _trailViewModel =
      widget.trailViewModel ?? TrailViewModel();
  late final FavoriteViewModel _favoriteViewModel =
      widget.favoriteViewModel ?? FavoriteViewModel();
  late final TripViewModel _tripViewModel =
      widget.tripViewModel ?? TripViewModel();

  @override
  void initState() {
    super.initState();
    _trailViewModel.addListener(_onViewModelChanged);
    _favoriteViewModel.addListener(_onViewModelChanged);
    _tripViewModel.addListener(_onViewModelChanged);
    _trailViewModel.loadTrails();
  }

  void _onViewModelChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _trailViewModel.removeListener(_onViewModelChanged);
    _favoriteViewModel.removeListener(_onViewModelChanged);
    _tripViewModel.removeListener(_onViewModelChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AppViewModelsScope(
      trailViewModel: _trailViewModel,
      favoriteViewModel: _favoriteViewModel,
      tripViewModel: _tripViewModel,
      child: widget.child,
    );
  }
}

class _AppViewModelsScope extends InheritedWidget {
  final TrailViewModel trailViewModel;
  final FavoriteViewModel favoriteViewModel;
  final TripViewModel tripViewModel;

  const _AppViewModelsScope({
    required this.trailViewModel,
    required this.favoriteViewModel,
    required this.tripViewModel,
    required super.child,
  });

  @override
  bool updateShouldNotify(covariant _AppViewModelsScope oldWidget) => true;
}
