import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/repositories/firebase_habit_repository.dart';
import '../../data/repositories/firebase_user_repository.dart';
import '../../data/repositories/firebase_authentication_repository.dart';
import '../../data/repositories/firebase_storage_repository.dart';
import '../../data/repositories/money_repository.dart';
import '../../data/repositories/calorie_repository.dart';
import '../../data/database/database_helper.dart';

// Auth
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final authRepositoryProvider = Provider<FirebaseAuthenticationRepository>((ref) {
  return FirebaseAuthenticationRepository(firebaseAuth: ref.watch(firebaseAuthProvider));
});

// Storage
final storageRepositoryProvider = Provider<FirebaseStorageRepository>((ref) {
  return FirebaseStorageRepository();
});

// User Repo
final userRepositoryProvider = Provider<FirebaseUserRepository>((ref) {
  return FirebaseUserRepository();
});

// Habit Repo - dependent on Auth
final habitRepositoryProvider = Provider<FirebaseHabitRepository>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  final uid = auth.currentUserId ?? 'guest_user'; // Fallback for dev/onboarding
  return FirebaseHabitRepository(userId: uid);
});

// TODO: Migrate MoneyRepository to Firebase or Keep Local
final databaseHelperProvider =
    Provider<DatabaseHelper>((ref) => DatabaseHelper.instance);

final moneyRepositoryProvider = Provider<MoneyRepository>((ref) {
  return MoneyRepository(ref.watch(databaseHelperProvider));
});

final calorieRepositoryProvider = Provider<CalorieRepository>((ref) {
  return CalorieRepository();
});
