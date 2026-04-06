import 'dart:math';
import '../../data/models/user_model.dart';
import '../../data/models/achievement_model.dart';

class GamificationLogic {
  static const int xpPerHabit = 15;
  static const int coinsPerHabit = 5;
  static const int xpPerStreakBonus = 50;
  static const int xpPerLevel = 200;

  static UserStats awardHabitCompletion(UserStats current,
      {bool isStreak = false}) {
    int newXp = current.xp + xpPerHabit + (isStreak ? xpPerStreakBonus : 0);
    int newCoins = current.coins + coinsPerHabit;
    int newTotal = current.totalHabitsCompleted + 1;
    int newLevel = (newXp / xpPerLevel).floor() + 1;

    UserStats stats = current.copyWith(
      xp: newXp,
      coins: newCoins,
      level: newLevel,
      totalHabitsCompleted: newTotal,
    );

    return _checkAchievements(stats);
  }

  static UserStats revertHabitCompletion(UserStats current,
      {bool isStreak = false}) {
    int newXp = max(0, current.xp - xpPerHabit - (isStreak ? xpPerStreakBonus : 0));
    int newCoins = max(0, current.coins - coinsPerHabit);
    int newTotal = max(0, current.totalHabitsCompleted - 1);
    int newLevel = (newXp / xpPerLevel).floor() + 1;

    return current.copyWith(
      xp: newXp,
      coins: newCoins,
      level: newLevel,
      totalHabitsCompleted: newTotal,
    );
  }

  static UserStats _checkAchievements(UserStats stats) {
    List<Achievement> unlocked = List.from(stats.achievements);
    
    // Achievement: First Step
    if (stats.totalHabitsCompleted >= 1 && !_hasAchievement(unlocked, 'first_step')) {
      unlocked.add(Achievement(
        id: 'first_step',
        title: 'First Step',
        description: 'Completed your first habit!',
        icon: '🎯',
        unlockedAt: DateTime.now(),
      ));
    }

    // Achievement: Beginner
    if (stats.level >= 2 && !_hasAchievement(unlocked, 'level_up_beginner')) {
      unlocked.add(Achievement(
        id: 'level_up_beginner',
        title: 'Level Up!',
        description: 'Reached Level 2. Keep it up!',
        icon: '🚀',
        unlockedAt: DateTime.now(),
      ));
    }

    // Achievement: Habit Hunter (10 habits)
    if (stats.totalHabitsCompleted >= 10 && !_hasAchievement(unlocked, 'habit_hunter')) {
      unlocked.add(Achievement(
        id: 'habit_hunter',
        title: 'Habit Hunter',
        description: 'Completed 10 habits in total.',
        icon: '🦁',
        unlockedAt: DateTime.now(),
      ));
    }

    // NEW: Streak Master (7 day streak)
    if (stats.currentStreak >= 7 && !_hasAchievement(unlocked, 'streak_master')) {
      unlocked.add(Achievement(
        id: 'streak_master',
        title: 'Streak Master',
        description: 'Achieved a 7-day streak!',
        icon: '🔥',
        unlockedAt: DateTime.now(),
      ));
    }

    // NEW: XP Explorer (100 XP)
    if (stats.xp >= 100 && !_hasAchievement(unlocked, 'xp_explorer')) {
      unlocked.add(Achievement(
        id: 'xp_explorer',
        title: 'XP Explorer',
        description: 'Earned 100 XP points.',
        icon: '⚡',
        unlockedAt: DateTime.now(),
      ));
    }

    // NEW: Level 5 Hero
    if (stats.level >= 5 && !_hasAchievement(unlocked, 'level5_hero')) {
      unlocked.add(Achievement(
        id: 'level5_hero',
        title: 'Level 5 Hero',
        description: 'Reached Level 5 - Habit Hero!',
        icon: '⭐',
        unlockedAt: DateTime.now(),
      ));
    }

    return stats.copyWith(achievements: unlocked);
  }

  static bool _hasAchievement(List<Achievement> list, String id) {
    return list.any((a) => a.id == id);
  }

  static int calculateLevel(int xp) {
    return (xp / xpPerLevel).floor() + 1;
  }
}
