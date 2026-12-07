import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pg_app/shared/model/pg_model.dart';

abstract class OwnerPGFormEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class OwnerPGLoadRequested extends OwnerPGFormEvent {
  final String pgId;
  final PGModel? initialPg;

  OwnerPGLoadRequested({required this.pgId, this.initialPg});

  @override
  List<Object?> get props => [pgId, initialPg];
}

class OwnerPGAddSubmitted extends OwnerPGFormEvent {
  final String ownerId;
  final PGModel pg;
  final List<XFile> pickedPhotos;

  OwnerPGAddSubmitted({
    required this.ownerId,
    required this.pg,
    required this.pickedPhotos,
  });

  @override
  List<Object?> get props => [ownerId, pg];
}

class OwnerPGUpdateSubmitted extends OwnerPGFormEvent {
  final String ownerId;
  final PGModel existingPg;
  final Map<String, dynamic> updatedFields;
  final List<String> existingPhotoUrls;
  final List<XFile> pickedPhotos;

  OwnerPGUpdateSubmitted({
    required this.ownerId,
    required this.existingPg,
    required this.updatedFields,
    required this.existingPhotoUrls,
    required this.pickedPhotos,
  });

  @override
  List<Object?> get props => [ownerId, existingPg.id];
}

class OwnerPGDeleteSubmitted extends OwnerPGFormEvent {
  final String pgId;

  OwnerPGDeleteSubmitted(this.pgId);

  @override
  List<Object?> get props => [pgId];
}
