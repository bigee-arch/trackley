import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/calorie_model.dart';
import 'dependency_injection.dart';

// Future Providers for data
final calorieGoalProvider = FutureProvider<CalorieGoal?>((ref) async {
  final repo = ref.watch(calorieRepositoryProvider);
  return await repo.getCalorieGoal();
});

final todayCalorieEntriesProvider = FutureProvider<List<CalorieEntry>>((ref) async {
  final repo = ref.watch(calorieRepositoryProvider);
  return await repo.getTodayEntries();
});

// Computed Stats Provider
final calorieStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final entries = await ref.watch(todayCalorieEntriesProvider.future);
  final goalData = await ref.watch(calorieGoalProvider.future);
  
  final total = entries.fold<int>(0, (sum, entry) => sum + entry.calories);
  final goal = goalData?.dailyGoal ?? 2000;
  final maintenance = goalData?.maintenanceCalories ?? 2500;
  final remaining = goal - total;
  
  // Real deficit = Maintenance - Intake
  final actualDeficit = maintenance - total;
  
  return {
    'total': total,
    'goal': goal,
    'maintenance': maintenance,
    'remaining': remaining,
    'deficit': actualDeficit,
    'goalObj': goalData,
  };
});

// State Notifier for potentially more complex logic (optional but kept for structure)
class CalorieState {
  final List<CalorieEntry> todayEntries;
  final CalorieGoal? goal;
  final bool isLoading;

  CalorieState({
    this.todayEntries = const [],
    this.goal,
    this.isLoading = false,
  });

  CalorieState copyWith({
    List<CalorieEntry>? todayEntries,
    CalorieGoal? goal,
    bool? isLoading,
  }) {
    return CalorieState(
      todayEntries: todayEntries ?? this.todayEntries,
      goal: goal ?? this.goal,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class CalorieNotifier extends StateNotifier<CalorieState> {
  final Ref ref;

  CalorieNotifier(this.ref) : super(CalorieState());

  Future<void> addEntry(CalorieEntry entry) async {
    await ref.read(calorieRepositoryProvider).addCalorieEntry(entry);
    ref.invalidate(todayCalorieEntriesProvider);
    ref.invalidate(calorieStatsProvider);
  }

  Future<void> deleteEntry(String id) async {
    await ref.read(calorieRepositoryProvider).deleteCalorieEntry(id);
    ref.invalidate(todayCalorieEntriesProvider);
    ref.invalidate(calorieStatsProvider);
  }

  Future<void> setGoal(CalorieGoal goal) async {
    await ref.read(calorieRepositoryProvider).setCalorieGoal(goal);
    ref.invalidate(calorieGoalProvider);
    ref.invalidate(calorieStatsProvider);
  }
}

final calorieNotifierProvider = StateNotifierProvider<CalorieNotifier, CalorieState>((ref) {
  return CalorieNotifier(ref);
});
