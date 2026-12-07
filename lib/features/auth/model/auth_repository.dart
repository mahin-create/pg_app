import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/firebase/firebase_service.dart';
import '../../../core/services/location/location_service.dart';
import '../../../core/services/widget/home_widget_service.dart';
import 'package:pg_app/shared/model/pg_model.dart';
import 'package:pg_app/shared/model/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .get()
        .timeout(const Duration(seconds: 12));
    final data = doc.data();
    if (data == null) return null;
    return UserModel.fromMap(doc.id, data);
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
    required String expectedRole,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user == null) {
      throw Exception('Sign in failed.');
    }

    final profile = await getUserProfile(user.uid);
    if (profile == null) {
      await _auth.signOut();
      throw Exception('Account profile not found.');
    }

    if (profile.role != expectedRole) {
      await _auth.signOut();
      final actualLabel = profile.role == AppConstants.roleOwner
          ? 'PG Owner'
          : 'User';
      throw Exception(
        'This account is registered as a $actualLabel. Please select $actualLabel to sign in.',
      );
    }

    return profile;
  }

  Future<UserModel> signUpUser({
    required UserModel userModel,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: userModel.email.trim(),
      password: password,
    );
    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw Exception('Account creation failed.');
    }

    final savedUser = UserModel(
      uid: firebaseUser.uid,
      name: userModel.name.trim(),
      email: userModel.email.trim(),
      role: AppConstants.roleUser,
      phone: userModel.phone.trim(),
      address: userModel.address.trim(),
      dob: userModel.dob,
      gender: userModel.gender,
      occupation: userModel.occupation,
      collegeName: userModel.collegeName.trim(),
      course: userModel.course.trim(),
      yearOfStudy: userModel.yearOfStudy.trim(),
      yearsOfExperience: userModel.yearsOfExperience.trim(),
      companyName: userModel.companyName.trim(),
      favouritePgIds: const [],
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .set(savedUser.toMap())
        .timeout(const Duration(seconds: 12));
    return savedUser;
  }

  Future<UserModel> signUpOwner({
    required UserModel ownerModel,
    required String password,
    required PGModel initialPg,
    required List<XFile> photoFiles,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: ownerModel.email.trim(),
      password: password,
    );
    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw Exception('Account creation failed.');
    }

    final savedOwner = UserModel(
      uid: firebaseUser.uid,
      name: ownerModel.name.trim().isNotEmpty
          ? ownerModel.name.trim()
          : initialPg.name.trim(),
      email: ownerModel.email.trim(),
      role: AppConstants.roleOwner,
      phone: ownerModel.phone.trim(),
      address: initialPg.address.trim(),
      pgName: initialPg.name.trim(),
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .set(savedOwner.toMap())
        .timeout(const Duration(seconds: 12));

    List<String> photoUrls = [];
    if (photoFiles.isNotEmpty) {
      photoUrls = await FirebaseService.uploadPGPhotos(
        ownerId: firebaseUser.uid,
        files: photoFiles,
      );
    }

    double? lat = initialPg.latitude;
    double? lng = initialPg.longitude;
    String area = initialPg.area;
    if ((lat == null || lng == null) && initialPg.address.trim().isNotEmpty) {
      final resolved = await LocationService.searchPlace(
        initialPg.address,
      ).timeout(const Duration(seconds: 4), onTimeout: () => null);
      if (resolved != null) {
        lat = resolved.latitude;
        lng = resolved.longitude;
        if (area.trim().isEmpty) area = resolved.area;
      }
    }

    final pgToSave = initialPg.copyWith(
      ownerId: firebaseUser.uid,
      ownerEmail: ownerModel.email.trim(),
      area: area,
      latitude: lat,
      longitude: lng,
      photos: photoUrls,
      createdAt: DateTime.now(),
    );

    final doc = await _firestore
        .collection('pgs')
        .add(pgToSave.toMap())
        .timeout(const Duration(seconds: 12));
    unawaited(
      HomeWidgetService.syncWidget(latestPg: pgToSave.copyWith(id: doc.id)),
    );

    return savedOwner;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
