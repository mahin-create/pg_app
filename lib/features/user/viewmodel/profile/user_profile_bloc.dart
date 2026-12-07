import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pg_app/shared/model/pg_repository.dart';
import 'user_profile_event.dart';
import 'user_profile_state.dart';

class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  final PGRepository repository;

  UserProfileBloc(this.repository) : super(const UserProfileState()) {
    on<UserProfileLoaded>(_onLoaded);
    on<UserProfileUpdateRequested>(_onUpdate);
  }

  Future<void> _onLoaded(
    UserProfileLoaded event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final user = await repository.getUserProfile(event.uid);
      emit(state.copyWith(user: user, status: ProfileStatus.loaded));
    } catch (e) {
      emit(state.copyWith(status: ProfileStatus.error, error: e.toString()));
    }
  }

  Future<void> _onUpdate(
    UserProfileUpdateRequested event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      await repository.updateUserProfile(event.uid, event.data);
      final updated = await repository.getUserProfile(event.uid);
      emit(state.copyWith(user: updated, status: ProfileStatus.saved));
    } catch (e) {
      emit(state.copyWith(status: ProfileStatus.error, error: e.toString()));
    }
  }
}
