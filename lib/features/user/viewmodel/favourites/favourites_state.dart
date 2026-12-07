import 'package:equatable/equatable.dart';
import 'package:pg_app/shared/model/pg_model.dart';

class FavouritesState extends Equatable {
  final List<PGModel> favouritePgs;
  final bool loading;

  const FavouritesState({
    this.favouritePgs = const [],
    this.loading = true,
  });

  @override
  List<Object?> get props => [favouritePgs, loading];
}
