import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/model/user_model.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'favourites_event.dart';
import 'favourites_state.dart';

class FavouritesBloc extends Bloc<FavouritesEvent, FavouritesState> {
  final PGRepository repository;
  StreamSubscription<List<PGModel>>? _pgSub;
  StreamSubscription<UserModel?>? _userSub;

  List<PGModel> _latestPgs = const [];
  List<String> _latestFavIds = const [];
  bool _hasPgs = false;
  bool _hasUser = false;

  FavouritesBloc(this.repository) : super(const FavouritesState()) {
    on<FavouritesStarted>(_onStarted);
    on<FavouritesRemoveRequested>(_onRemove);
    on<FavouritesDataUpdated>(_onDataUpdated);
  }

  Future<void> _onStarted(
    FavouritesStarted event,
    Emitter<FavouritesState> emit,
  ) async {
    await _pgSub?.cancel();
    await _userSub?.cancel();

    _pgSub = repository.getAllPGs().listen(
      (pgs) {
        _latestPgs = pgs;
        _hasPgs = true;
        add(FavouritesDataUpdated(allPgs: _latestPgs, favIds: _latestFavIds));
      },
      onError: (_) {
        _hasPgs = true;
        add(FavouritesDataUpdated(allPgs: _latestPgs, favIds: _latestFavIds));
      },
    );

    if (event.uid.isNotEmpty) {
      _userSub = repository.streamUserProfile(event.uid).listen(
        (user) {
          _latestFavIds = user?.favouritePgIds ?? const [];
          _hasUser = true;
          add(
            FavouritesDataUpdated(allPgs: _latestPgs, favIds: _latestFavIds),
          );
        },
        onError: (_) {
          _hasUser = true;
          add(
            FavouritesDataUpdated(allPgs: _latestPgs, favIds: _latestFavIds),
          );
        },
      );
    } else {
      _hasUser = true;
    }
  }

  Future<void> _onRemove(
    FavouritesRemoveRequested event,
    Emitter<FavouritesState> emit,
  ) async {
    if (event.uid.isEmpty) return;
    await repository.toggleFavourite(uid: event.uid, pgId: event.pgId);
  }

  void _onDataUpdated(
    FavouritesDataUpdated event,
    Emitter<FavouritesState> emit,
  ) {
    final favs = event.allPgs
        .where((pg) => event.favIds.contains(pg.id))
        .toList();
    emit(FavouritesState(favouritePgs: favs, loading: !(_hasPgs && _hasUser)));
  }

  @override
  Future<void> close() async {
    await _pgSub?.cancel();
    await _userSub?.cancel();
    return super.close();
  }
}
