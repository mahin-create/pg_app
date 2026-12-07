import 'package:equatable/equatable.dart';
import 'package:pg_app/shared/model/pg_model.dart';

class PGDetailsState extends Equatable {
  final PGModel? pg;
  final bool isFavourite;
  final bool loading;

  const PGDetailsState({
    this.pg,
    this.isFavourite = false,
    this.loading = true,
  });

  PGDetailsState copyWith({
    PGModel? pg,
    bool? isFavourite,
    bool? loading,
  }) {
    return PGDetailsState(
      pg: pg ?? this.pg,
      isFavourite: isFavourite ?? this.isFavourite,
      loading: loading ?? this.loading,
    );
  }

  @override
  List<Object?> get props => [pg, isFavourite, loading];
}
