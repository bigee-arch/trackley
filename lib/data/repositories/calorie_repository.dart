import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/calorie_model.dart';

class CalorieRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  // Get today's calorie entries
  Future<List<CalorieEntry>> getTodayEntries() async {
    if (_userId == null) return [];
    
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    
    final snapshot = await _firestore
        .collection('users')
        .doc(_userId)
        .collection('calories')
        .where('date', isEqualTo: todayStr)
        .orderBy('created_at', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      return CalorieEntry.fromMap(doc.data(), doc.id);
    }).toList();
  }

  // Add calorie entry
  Future<void> addCalorieEntry(CalorieEntry entry) async {
    if (_userId == null) return;

    await _firestore
        .collection('users')
        .doc(_userId)
        .collection('calories')
        .add(entry.toMap());
  }

  // Delete calorie entry
  Future<void> deleteCalorieEntry(String id) async {
    if (_userId == null) return;

    await _firestore
        .collection('users')
        .doc(_userId)
        .collection('calories')
        .doc(id)
        .delete();
  }

  // Get calorie goal
  Future<CalorieGoal?> getCalorieGoal() async {
    if (_userId == null) return null;

    final doc = await _firestore
        .collection('users')
        .doc(_userId)
        .collection('settings')
        .doc('calorie_goal')
        .get();

    if (!doc.exists) return null;
    return CalorieGoal.fromMap(doc.data()!);
  }

  // Set calorie goal
  Future<void> setCalorieGoal(CalorieGoal goal) async {
    if (_userId == null) return;

    await _firestore
        .collection('users')
        .doc(_userId)
        .collection('settings')
        .doc('calorie_goal')
        .set(goal.toMap());
  }

  // Get total calories for today
  Future<int> getTodayTotal() async {
    final entries = await getTodayEntries();
    return entries.fold<int>(0, (total, entry) => total + entry.calories);
  }

  // Get entries for a date range
  Future<List<CalorieEntry>> getEntriesForDateRange(DateTime start, DateTime end) async {
    if (_userId == null) return [];

    final snapshot = await _firestore
        .collection('users')
        .doc(_userId)
        .collection('calories')
        .where('date', isGreaterThanOrEqualTo: start.toIso8601String().split('T')[0])
        .where('date', isLessThanOrEqualTo: end.toIso8601String().split('T')[0])
        .orderBy('date', descending: true)
        .orderBy('created_at', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = int.tryParse(doc.id) ?? 0;
      return CalorieEntry.fromMap(data);
    }).toList();
  }
}
