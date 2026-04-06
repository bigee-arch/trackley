import 'achievement_model.dart';

class UserStats {
  final String? id; 
  final String displayName;
  final String? profileImage; // Local path or URL
  final int xp;
  final int level;
  final int coins;
  final int totalHabitsCompleted;
  final int currentStreak;
  final int longestStreak;
  final String lastActiveDate; // YYYY-MM-DD
  final List<Achievement> achievements;

  UserStats({
    this.id,
    this.displayName = 'Hero',
    this.profileImage,
    this.xp = 0,
    this.level = 1,
    this.coins = 0,
    this.totalHabitsCompleted = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    required this.lastActiveDate,
    this.achievements = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'display_name': displayName,
      'profile_image': profileImage,
      'xp': xp,
      'level': level,
      'coins': coins,
      'total_habits_completed': totalHabitsCompleted,
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'last_active_date': lastActiveDate,
      'achievements': achievements.map((a) => a.toMap()).toList(),
    };
  }

  Map<String, dynamic> toSqlMap() {
    return {
      'id': id,
      'display_name': displayName,
      'profile_image': profileImage,
      'xp': xp,
      'level': level,
      'coins': coins,
      'total_habits_completed': totalHabitsCompleted,
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'last_active_date': lastActiveDate,
    };
  }

  factory UserStats.fromMap(Map<String, dynamic> map, [String? docId]) {
    return UserStats(
      id: docId ?? map['id']?.toString(),
      displayName: map['display_name'] ?? 'Hero',
      profileImage: map['profile_image'],
      xp: map['xp'] ?? 0,
      level: map['level'] ?? 1,
      coins: map['coins'] ?? 0,
      totalHabitsCompleted: map['total_habits_completed'] ?? 0,
      currentStreak: map['current_streak'] ?? 0,
      longestStreak: map['longest_streak'] ?? 0,
      lastActiveDate: map['last_active_date'] ?? '',
      achievements: (map['achievements'] as List? ?? [])
          .map((a) => Achievement.fromMap(a as Map<String, dynamic>))
          .toList(),
    );
  }

  UserStats copyWith({
    String? displayName,
    String? profileImage,
    int? xp,
    int? level,
    int? coins,
    int? totalHabitsCompleted,
    int? currentStreak,
    int? longestStreak,
    String? lastActiveDate,
    List<Achievement>? achievements,
  }) {
    return UserStats(
      id: id,
      displayName: displayName ?? this.displayName,
      profileImage: profileImage ?? this.profileImage,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      coins: coins ?? this.coins,
      totalHabitsCompleted: totalHabitsCompleted ?? this.totalHabitsCompleted,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      achievements: achievements ?? this.achievements,
    );
  }
}

