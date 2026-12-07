import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:pg_app/core/services/widget/home_widget_service.dart';
import 'pg_model.dart';
import 'user_model.dart';

class PGRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _pgCollection =>
      _db.collection('pgs');

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _db.collection('users');

  Future<String> addPG(PGModel pg) async {
    final doc = await _pgCollection.add(pg.toMap());
    final created = pg.copyWith(id: doc.id);
    await HomeWidgetService.syncWidget(latestPg: created);
    return doc.id;
  }

  Stream<List<PGModel>> getAllPGs() {
    return _pgCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PGModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<PGModel>> getOwnerPGs(String ownerId) {
    return _pgCollection
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs
              .map((doc) => PGModel.fromMap(doc.id, doc.data()))
              .toList();
          items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return items;
        });
  }

  Future<PGModel?> getPGById(String id) async {
    final doc = await _pgCollection.doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return PGModel.fromMap(doc.id, doc.data()!);
  }

  Future<void> updatePG(String id, Map<String, dynamic> data) async {
    await _pgCollection.doc(id).update(data);
  }

  Future<void> deletePG(String id) async {
    await _pgCollection.doc(id).delete();
  }

  Stream<UserModel?> streamUserProfile(String uid) {
    return _usersCollection.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromMap(doc.id, doc.data()!);
    });
  }

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _usersCollection.doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromMap(doc.id, doc.data()!);
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _usersCollection.doc(uid).update(data);
  }

  /// Atomically toggles a PG in the user's favourites and updates only the
  /// aggregate [favouriteCount] on the PG document so owners never access
  /// any user's personal data.
  Future<bool> toggleFavourite({
    required String uid,
    required String pgId,
  }) async {
    return _db.runTransaction((tx) async {
      final userRef = _usersCollection.doc(uid);
      final pgRef = _pgCollection.doc(pgId);

      final userSnap = await tx.get(userRef);
      final pgSnap = await tx.get(pgRef);

      final favIds = List<String>.from(
        userSnap.data()?['favouritePgIds'] ?? const [],
      );
      final currentCount =
          (pgSnap.data()?['favouriteCount'] as num?)?.toInt() ?? 0;

      final isCurrentlyFav = favIds.contains(pgId);
      if (isCurrentlyFav) {
        favIds.remove(pgId);
        final nextCount = (currentCount - 1).clamp(0, 999999);
        tx.update(userRef, {'favouritePgIds': favIds});
        if (pgSnap.exists) {
          tx.update(pgRef, {'favouriteCount': nextCount});
        }
        return false;
      } else {
        favIds.add(pgId);
        final nextCount = currentCount + 1;
        tx.update(userRef, {'favouritePgIds': favIds});
        if (pgSnap.exists) {
          tx.update(pgRef, {'favouriteCount': nextCount});
        }
        return true;
      }
    });
  }
}
