import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseUserRepository {
  final FirebaseFirestore _firestore;

  FirebaseUserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> createUser(UserStats user) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception("No user logged in");
    await _firestore
        .collection('users')
        .doc(uid)
        .set(user.toMap());
  }

  Future<UserStats?> getUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserStats.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Adapter for existing providers
  Future<UserStats> getUserStats() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) throw Exception("User not authenticated");

      final user = await getUser(uid); 
      if (user != null) return user;
  
      // Create if not exists
      final newUser = UserStats(
          id: uid, 
          displayName: 'Hero',
          lastActiveDate: DateTime.now().toIso8601String()
      );
      await createUser(newUser); 
      return newUser;
    } catch (e) {
      // Fallback for offline/error
      return UserStats(
          id: 'offline', 
          displayName: 'Guest (Offline)',
          lastActiveDate: DateTime.now().toIso8601String()
      );
    }
  }

  Future<void> updateUserStats(UserStats user) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _firestore
        .collection('users')
        .doc(uid)
        .update(user.toMap());
  }

  Future<List<UserStats>> getLeaderboard() async {
    final query = await _firestore
        .collection('users')
        .orderBy('xp', descending: true)
        .limit(20)
        .get();
    
    return query.docs.map((e) => UserStats.fromMap(e.data(), e.id)).toList();
  }

  // Social
  Future<void> sendFriendRequest(String currentUid, String targetEmail) async {
    // 1. Find target user by email
    final query = await _firestore
        .collection('users')
        .where('email', isEqualTo: targetEmail)
        .limit(1)
        .get();

    if (query.docs.isEmpty) throw Exception('User not found');
    
    final targetUid = query.docs.first.id;
    if (targetUid == currentUid) throw Exception('Cannot add yourself');

    // 2. Add to request subcollection
    await _firestore
        .collection('users')
        .doc(targetUid)
        .collection('friend_requests')
        .doc(currentUid)
        .set({
          'from_id': currentUid, 
          'from_name': FirebaseAuth.instance.currentUser?.displayName ?? 'Someone',
          'status': 'pending', 
          'timestamp': FieldValue.serverTimestamp()
        });
  }

  Stream<List<Map<String, dynamic>>> getFriendRequests() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value([]);
    
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('friend_requests')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  Future<void> acceptFriendRequest(String requesterUid) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    // 1. Mark as accepted
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('friend_requests')
        .doc(requesterUid)
        .update({'status': 'accepted'});

    // 2. Add to both users' friends list
    await _firestore.collection('users').doc(uid).update({
      'friends': FieldValue.arrayUnion([requesterUid])
    });
    await _firestore.collection('users').doc(requesterUid).update({
      'friends': FieldValue.arrayUnion([uid])
    });
  }

  Future<List<UserStats>> getFriends() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    final userDoc = await _firestore.collection('users').doc(uid).get();
    final List<String> friendIds = List<String>.from(userDoc.data()?['friends'] ?? []);
    
    if (friendIds.isEmpty) return [];

    final query = await _firestore
        .collection('users')
        .where(FieldPath.documentId, whereIn: friendIds)
        .get();

    return query.docs.map((e) => UserStats.fromMap(e.data(), e.id)).toList();
  }
}
