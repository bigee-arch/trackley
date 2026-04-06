import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/habit_model.dart';

class FirebaseHabitRepository {
  final FirebaseFirestore _firestore;
  final String userId; 

  FirebaseHabitRepository({
    required this.userId, 
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _habitsRef => 
      _firestore.collection('users').doc(userId).collection('habits');
      
  CollectionReference get _logsRef => 
      _firestore.collection('users').doc(userId).collection('logs');

  Stream<List<Habit>> getHabitsStream() {
    return _habitsRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Habit.fromMap(data);
      }).toList();
    });
  }

  Future<List<Habit>> getHabits() async {
    final snapshot = await _habitsRef.get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Habit.fromMap(data); 
    }).toList();
  }

  Future<int> createHabit(Habit habit) async {
    // Generate an ID if needed. For Firebase, we usually let it gen ID.
    // If Model expects int ID, we must gen an int.
    final intId = DateTime.now().millisecondsSinceEpoch; // Simple int ID gen
    final newHabit = habit.copyWithID(intId);
    
    // Use the int ID as the document ID for query consistency
    // We don't await the set to return the ID immediately if called without await,
    // but the repository itself should return the ID.
    _habitsRef.doc(intId.toString()).set(newHabit.toMap());
    
    return intId;
  }

  Future<void> updateHabit(Habit habit) async {
    if (habit.id == null) return;
    await _habitsRef.doc(habit.id.toString()).update(habit.toMap());
  }
  
  Future<void> deleteHabit(int habitId) async {
      await _habitsRef.doc(habitId.toString()).delete();
  }

  Stream<List<HabitLog>> getLogsStream(DateTime date) {
    final dateStr = date.toIso8601String().split('T')[0];
    return _logsRef.where('date', isEqualTo: dateStr).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return HabitLog.fromMap(data);
      }).toList();
    });
  }

  Future<List<HabitLog>> getLogsForDate(DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    
    final query = await _logsRef.where('date', isEqualTo: dateStr).get();
    
    return query.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return HabitLog.fromMap(data);
    }).toList();
  }

  Future<void> logCompletion(int habitId, DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    // Check if duplicate
    final query = await _logsRef
        .where('habit_id', isEqualTo: habitId)
        .where('date', isEqualTo: dateStr)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      await _logsRef.add({
        'habit_id': habitId,
        'date': dateStr,
        'value': 1,
        'completed_at': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> removeCompletion(int habitId, DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final query = await _logsRef
        .where('habit_id', isEqualTo: habitId)
        .where('date', isEqualTo: dateStr)
        .get();
        
    for (var doc in query.docs) {
      await doc.reference.delete();
    }
  }
}

// Extension to help with ID until Model is fully refactored
extension HabitExt on Habit {
    Habit copyWithID(int newId) {
        return Habit(
            id: newId,
            title: title,
            description: description,
            color: color,
            iconCode: iconCode,
            frequencyType: frequencyType,
            frequencyDays: frequencyDays,
             targetPerDay: targetPerDay,
            createdAt: createdAt,
            isArchived: isArchived,
            currentStreak: currentStreak,
            longestStreak: longestStreak,
            lastCompletedDate: lastCompletedDate,
        );
    }
}
