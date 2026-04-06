import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import '../../domain/logic/gamification_logic.dart';
import 'dependency_injection.dart';

final userStatsProvider =
    StateNotifierProvider<UserStatsNotifier, AsyncValue<UserStats>>((ref) {
  return UserStatsNotifier(ref);
});

class UserStatsNotifier extends StateNotifier<AsyncValue<UserStats>> {
  final Ref ref;

  UserStatsNotifier(this.ref) : super(const AsyncValue.loading()) {
    loadStats();
  }

  Future<void> loadStats() async {
    try {
      final repo = ref.read(userRepositoryProvider);
      final stats = await repo.getUserStats();
      state = AsyncValue.data(stats);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> onHabitCompletion({bool isStreak = false}) async {
    final stats = state.value;
    if (stats == null) return;

    final newStats =
        GamificationLogic.awardHabitCompletion(stats, isStreak: isStreak);

    // Optimistic Update
    state = AsyncValue.data(newStats);

    // Save to DB (Background)
    ref.read(userRepositoryProvider).updateUserStats(newStats).catchError((e) {
      // Logic to revert or ignore
    });
  }

  Future<void> revertHabitCompletion({bool isStreak = false}) async {
    final stats = state.value;
    if (stats == null) return;

    final newStats =
        GamificationLogic.revertHabitCompletion(stats, isStreak: isStreak);

    // Optimistic Update
    state = AsyncValue.data(newStats);

    // Save to DB (Background)
    ref.read(userRepositoryProvider).updateUserStats(newStats).catchError((e) {
      // Revert?
    });
  }

  Future<void> updateProfile({String? displayName, String? profileImage}) async {
    final stats = state.value;
    if (stats == null) return;

    final newStats = stats.copyWith(
      displayName: displayName,
      profileImage: profileImage,
    );

    // Save
    await ref.read(userRepositoryProvider).updateUserStats(newStats);
    state = AsyncValue.data(newStats);
  }
}
