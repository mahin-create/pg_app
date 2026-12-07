import 'package:equatable/equatable.dart';

abstract class OwnerProfileEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class OwnerProfileLoaded extends OwnerProfileEvent {
  final String uid;
  OwnerProfileLoaded(this.uid);
  @override
  List<Object?> get props => [uid];
}

class OwnerProfileUpdateRequested extends OwnerProfileEvent {
  final String uid;
  final Map<String, dynamic> data;

  OwnerProfileUpdateRequested({required this.uid, required this.data});

  @override
  List<Object?> get props => [uid, data];
}
