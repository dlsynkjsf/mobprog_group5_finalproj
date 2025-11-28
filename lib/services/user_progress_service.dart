import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_progress.dart';

class UserProgressService {
  UserProgressService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String _collection = 'users';

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection(_collection);

  Future<void> ensureProfile(String uid) async {
    final doc = _usersCollection.doc(uid);
    final snapshot = await doc.get();
    if (snapshot.exists) return;

    await doc.set({
      'xp': 0,
      'level': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<UserProgress> progressStream(String uid) {
    return _usersCollection.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) {
        return UserProgress.initial();
      }

      final xp = (data['xp'] ?? 0) as int;
      final level = LevelingSystem.levelForXp(xp);
      return UserProgress.fromXp(xp, level);
    });
  }

  Future<void> recordSuccessfulDiscovery(String uid) async {
    final docRef = _usersCollection.doc(uid);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      final currentXp = snapshot.data()?['xp'] ?? 0;
      final newXp = (currentXp as int) + LevelingSystem.xpPerDiscovery;
      final newLevel = LevelingSystem.levelForXp(newXp);
      transaction.set(docRef, {
        'xp': newXp,
        'level': newLevel,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }
}
