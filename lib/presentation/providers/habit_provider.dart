import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/habit_model.dart';
import 'dependency_injection.dart';
import 'user_provider.dart';

class HabitWithStatus {
  final Habit habit;
  final bool isCompleted;

  HabitWithStatus({required this.habit, required this.isCompleted});
}

// Improved provider setup for live updates
final habitsStreamProvider = StreamProvider<List<Habit>>((ref) {
  return ref.watch(habitRepositoryProvider).getHabitsStream();
});

// habitsProvider wraps the stream for easy access and mutations
final habitsProvider = AsyncNotifierProvider<HabitsNotifier, List<Habit>>(() {
  return HabitsNotifier();
});

class HabitsNotifier extends AsyncNotifier<List<Habit>> {
  @override
  Future<List<Habit>> build() async {
    // Watch the stream provider. This makes the notifier reactive to Firestore snapshots.
    final asyncHabits = ref.watch(habitsStreamProvider);
    return asyncHabits.value ?? [];
  }

  Future<int> addHabit(Habit habit) async {
    // Firestore provides optimistic updates via streams out-of-the-box.
    // We initiate the write and return the ID immediately.
    return await ref.read(habitRepositoryProvider).createHabit(habit);
  }

  Future<void> deleteHabit(int habitId) async {
    await ref.read(habitRepositoryProvider).deleteHabit(habitId);
  }
}

final todaysHabitsProvider =
    AsyncNotifierProvider<TodaysHabitsNotifier, List<HabitWithStatus>>(() {
  return TodaysHabitsNotifier();
});

final todaysLogsStreamProvider = StreamProvider<List<HabitLog>>((ref) {
  return ref.watch(habitRepositoryProvider).getLogsStream(DateTime.now());
});

class TodaysHabitsNotifier extends AsyncNotifier<List<HabitWithStatus>> {
  @override
  Future<List<HabitWithStatus>> build() async {
    // Watch both habits and logs streams
    final habits = ref.watch(habitsStreamProvider).value ?? [];
    final logs = ref.watch(todaysLogsStreamProvider).value ?? [];

    final today = DateTime.now();

    // Filter habits based on Frequency
    final filteredHabits = habits.where((h) {
      if (h.isArchived) return false;
      if (h.frequencyType == 'daily') return true;
      if (h.frequencyType == 'weekly') {
        int weekday = today.weekday; // 1 = Mon, 7 = Sun
        return h.frequencyDays.contains(weekday.toString());
      }
      return false;
    }).toList();

    return filteredHabits.map((habit) {
      final isCompleted = logs.any((log) => log.habitId == habit.id);
      return HabitWithStatus(habit: habit, isCompleted: isCompleted);
    }).toList();
  }

  Future<void> deleteHabit(int habitId) async {
    // Check if habit was completed today, if so, revert XP to prevent farming
    final habitItem = state.value?.where((h) => h.habit.id == habitId).firstOrNull;
    if (habitItem != null && habitItem.isCompleted) {
      final repo = ref.read(habitRepositoryProvider);
      final today = DateTime.now();
      await repo.removeCompletion(habitId, today);
      await ref.read(userStatsProvider.notifier).revertHabitCompletion(isStreak: false);
    }
    await ref.read(habitsProvider.notifier).deleteHabit(habitId);
  }

  final Set<int> _processingHabits = {};

  Future<void> toggleHabit(Habit habit, bool currentStatus) async {
    if (habit.id == null || _processingHabits.contains(habit.id)) return;
    _processingHabits.add(habit.id!);

    final today = DateTime.now();

    // OPTIMISTIC UPDATE: Update state immediately
    state = AsyncValue.data([
      for (final item in state.value ?? [])
        if (item.habit.id == habit.id)
          HabitWithStatus(habit: item.habit, isCompleted: !currentStatus)
        else
          item
    ]);

    // Fire and forget the write (or handle error silently/toast)
    // We don't await this to keep UI responsive. Firestore handles the queue.
    try {
      await _performToggle(habit, currentStatus, today);
    } finally {
      _processingHabits.remove(habit.id);
    }
  }

  Future<void> _performToggle(Habit habit, bool currentStatus, DateTime today) async {
    final repo = ref.read(habitRepositoryProvider);
    try {
      if (currentStatus) {
        await repo.removeCompletion(habit.id!, today);
        await ref.read(userStatsProvider.notifier).revertHabitCompletion(isStreak: false);
      } else {
        await repo.logCompletion(habit.id!, today);
        await ref.read(userStatsProvider.notifier).onHabitCompletion(isStreak: false);
      }
      // Eventually refresh to ensure consistency, but we already updated UI optimistically
      // ref.invalidate(habitsProvider); 
    } catch (e) {
      // Revert optimization on error? For now, we assume success or offline queue.
    }
  }
}
