import 'package:equatable/equatable.dart';
import 'package:pg_app/shared/model/pg_model.dart';

class OwnerDashboardState extends Equatable {
  final List<PGModel> pgs;
  final bool loading;
  final bool deleting;
  final String? feedbackMessage;

  const OwnerDashboardState({
    this.pgs = const [],
    this.loading = true,
    this.deleting = false,
    this.feedbackMessage,
  });

  int get totalFavourites =>
      pgs.fold<int>(0, (sum, pg) => sum + pg.favouriteCount);

  OwnerDashboardState copyWith({
    List<PGModel>? pgs,
    bool? loading,
    bool? deleting,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return OwnerDashboardState(
      pgs: pgs ?? this.pgs,
      loading: loading ?? this.loading,
      deleting: deleting ?? this.deleting,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [pgs, loading, deleting, feedbackMessage];
}
