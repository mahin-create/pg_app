import 'package:equatable/equatable.dart';

abstract class UserProfileEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class UserProfileLoaded extends UserProfileEvent {
  final String uid;
  UserProfileLoaded(this.uid);
  @override
  List<Object?> get props => [uid];
}

class UserProfileUpdateRequested extends UserProfileEvent {
  final String uid;
  final Map<String, dynamic> data;

  UserProfileUpdateRequested({required this.uid, required this.data});

  @override
  List<Object?> get props => [uid, data];
}
