import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/widget/home_widget_service.dart';
import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'owner_dashboard_event.dart';
import 'owner_dashboard_state.dart';

class OwnerDashboardBloc
    extends Bloc<OwnerDashboardEvent, OwnerDashboardState> {
  final PGRepository repository;
  StreamSubscription<List<PGModel>>? _pgSub;

  OwnerDashboardBloc(this.repository) : super(const OwnerDashboardState()) {
    on<OwnerDashboardStarted>(_onStarted);
    on<OwnerDashboardPGsUpdated>(_onPgsUpdated);
    on<OwnerDashboardDeletePGRequested>(_onDeletePg);
  }

  Future<void> _onStarted(
    OwnerDashboardStarted event,
    Emitter<OwnerDashboardState> emit,
  ) async {
    await _pgSub?.cancel();
    if (event.ownerId.isEmpty) {
      emit(const OwnerDashboardState(pgs: [], loading: false));
      return;
    }

    _pgSub = repository.getOwnerPGs(event.ownerId).listen(
      (pgs) {
        add(OwnerDashboardPGsUpdated(pgs));
      },
      onError: (_) {
        add(OwnerDashboardPGsUpdated(const []));
      },
    );
  }

  Future<void> _onPgsUpdated(
    OwnerDashboardPGsUpdated event,
    Emitter<OwnerDashboardState> emit,
  ) async {
    if (event.pgs.isNotEmpty) {
      await HomeWidgetService.syncWidget(latestPg: event.pgs.first);
    }
    emit(
      state.copyWith(
        pgs: event.pgs,
        loading: false,
        clearFeedback: true,
      ),
    );
  }

  Future<void> _onDeletePg(
    OwnerDashboardDeletePGRequested event,
    Emitter<OwnerDashboardState> emit,
  ) async {
    emit(state.copyWith(deleting: true, clearFeedback: true));
    try {
      await repository.deletePG(event.pgId);
      emit(
        state.copyWith(
          deleting: false,
          feedbackMessage: 'PG deleted successfully.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          deleting: false,
          feedbackMessage: 'Failed to delete PG: $e',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _pgSub?.cancel();
    return super.close();
  }
}
