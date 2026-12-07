import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/firebase/firebase_service.dart';
import '../../../../core/services/location/location_service.dart';
import '../../../../core/services/widget/home_widget_service.dart';
import 'package:pg_app/shared/model/pg_repository.dart';
import 'owner_pg_form_event.dart';
import 'owner_pg_form_state.dart';

class OwnerPGFormBloc extends Bloc<OwnerPGFormEvent, OwnerPGFormState> {
  final PGRepository repository;

  OwnerPGFormBloc(this.repository) : super(const OwnerPGFormState()) {
    on<OwnerPGLoadRequested>(_onLoad);
    on<OwnerPGAddSubmitted>(_onAdd);
    on<OwnerPGUpdateSubmitted>(_onUpdate);
    on<OwnerPGDeleteSubmitted>(_onDelete);
  }

  Future<void> _onLoad(
    OwnerPGLoadRequested event,
    Emitter<OwnerPGFormState> emit,
  ) async {
    if (event.initialPg != null) {
      emit(OwnerPGFormState(status: OwnerPGFormStatus.ready, pg: event.initialPg));
      return;
    }

    emit(const OwnerPGFormState(status: OwnerPGFormStatus.loading));
    try {
      final pg = await repository.getPGById(event.pgId);
      emit(OwnerPGFormState(status: OwnerPGFormStatus.ready, pg: pg));
    } catch (e) {
      emit(OwnerPGFormState(status: OwnerPGFormStatus.error, error: e.toString()));
    }
  }

  Future<void> _onAdd(
    OwnerPGAddSubmitted event,
    Emitter<OwnerPGFormState> emit,
  ) async {
    emit(state.copyWith(status: OwnerPGFormStatus.submitting));
    try {
      final profile = await repository.getUserProfile(event.ownerId);
      List<String> photoUrls = [];
      if (event.pickedPhotos.isNotEmpty) {
        photoUrls = await FirebaseService.uploadPGPhotos(
          ownerId: event.ownerId,
          files: event.pickedPhotos,
        );
      }

      double? lat = event.pg.latitude;
      double? lng = event.pg.longitude;
      String area = event.pg.area;
      if ((lat == null || lng == null) && event.pg.address.trim().isNotEmpty) {
        final resolved = await LocationService.searchPlace(
          event.pg.address,
        ).timeout(const Duration(seconds: 4), onTimeout: () => null);
        if (resolved != null) {
          lat = resolved.latitude;
          lng = resolved.longitude;
          if (area.trim().isEmpty) area = resolved.area;
        }
      }

      final pg = event.pg.copyWith(
        ownerId: event.ownerId,
        ownerEmail: profile?.email ?? '',
        area: area,
        latitude: lat,
        longitude: lng,
        photos: photoUrls,
      );
      final id = await repository.addPG(pg);
      emit(
        OwnerPGFormState(
          status: OwnerPGFormStatus.success,
          pg: pg.copyWith(id: id),
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: OwnerPGFormStatus.error, error: e.toString()));
    }
  }

  Future<void> _onUpdate(
    OwnerPGUpdateSubmitted event,
    Emitter<OwnerPGFormState> emit,
  ) async {
    emit(state.copyWith(status: OwnerPGFormStatus.submitting));
    try {
      List<String> uploadedUrls = [];
      if (event.pickedPhotos.isNotEmpty) {
        uploadedUrls = await FirebaseService.uploadPGPhotos(
          ownerId: event.ownerId,
          files: event.pickedPhotos,
        );
      }

      final combinedPhotos = [...event.existingPhotoUrls, ...uploadedUrls];
      final payload = Map<String, dynamic>.from(event.updatedFields)
        ..['photos'] = combinedPhotos;

      final address = (payload['address'] ?? '').toString().trim();
      if ((payload['latitude'] == null || payload['longitude'] == null) &&
          address.isNotEmpty) {
        final resolved = await LocationService.searchPlace(
          address,
        ).timeout(const Duration(seconds: 4), onTimeout: () => null);
        if (resolved != null) {
          payload['latitude'] = resolved.latitude;
          payload['longitude'] = resolved.longitude;
          if ((payload['area'] ?? '').toString().trim().isEmpty) {
            payload['area'] = resolved.area;
          }
        }
      }

      await repository.updatePG(event.existingPg.id, payload);

      await HomeWidgetService.syncWidget(
        latestPg: event.existingPg.copyWith(
          name: (payload['name'] ?? event.existingPg.name).toString(),
          address: (payload['address'] ?? event.existingPg.address).toString(),
          area: (payload['area'] ?? event.existingPg.area).toString(),
          minRent: (payload['minRent'] as double?) ?? event.existingPg.minRent,
          maxRent: (payload['maxRent'] as double?) ?? event.existingPg.maxRent,
        ),
      );

      emit(state.copyWith(status: OwnerPGFormStatus.success));
    } catch (e) {
      emit(state.copyWith(status: OwnerPGFormStatus.error, error: e.toString()));
    }
  }

  Future<void> _onDelete(
    OwnerPGDeleteSubmitted event,
    Emitter<OwnerPGFormState> emit,
  ) async {
    emit(state.copyWith(status: OwnerPGFormStatus.submitting));
    try {
      await repository.deletePG(event.pgId);
      emit(state.copyWith(status: OwnerPGFormStatus.deleted));
    } catch (e) {
      emit(state.copyWith(status: OwnerPGFormStatus.error, error: e.toString()));
    }
  }
}
