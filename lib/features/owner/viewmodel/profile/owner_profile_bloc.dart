import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pg_app/shared/model/pg_repository.dart';
import 'owner_profile_event.dart';
import 'owner_profile_state.dart';

class OwnerProfileBloc extends Bloc<OwnerProfileEvent, OwnerProfileState> {
  final PGRepository repository;

  OwnerProfileBloc(this.repository) : super(const OwnerProfileState()) {
    on<OwnerProfileLoaded>(_onLoaded);
    on<OwnerProfileUpdateRequested>(_onUpdate);
  }

  Future<void> _onLoaded(
    OwnerProfileLoaded event,
    Emitter<OwnerProfileState> emit,
  ) async {
    emit(state.copyWith(status: OwnerProfileStatus.loading));
    try {
      final owner = await repository.getUserProfile(event.uid);
      emit(state.copyWith(owner: owner, status: OwnerProfileStatus.loaded));
    } catch (e) {
      emit(
        state.copyWith(status: OwnerProfileStatus.error, error: e.toString()),
      );
    }
  }

  Future<void> _onUpdate(
    OwnerProfileUpdateRequested event,
    Emitter<OwnerProfileState> emit,
  ) async {
    emit(state.copyWith(status: OwnerProfileStatus.saving));
    try {
      await repository.updateUserProfile(event.uid, event.data);
      final updated = await repository.getUserProfile(event.uid);
      emit(state.copyWith(owner: updated, status: OwnerProfileStatus.saved));
    } catch (e) {
      emit(
        state.copyWith(status: OwnerProfileStatus.error, error: e.toString()),
      );
    }
  }
}
