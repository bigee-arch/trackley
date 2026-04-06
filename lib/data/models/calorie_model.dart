class CalorieEntry {
  final String? id;
  final DateTime date;
  final int calories;
  final String description;
  final String mealType; // 'breakfast', 'lunch', 'dinner', 'snack'
  final DateTime createdAt;

  CalorieEntry({
    this.id,
    required this.date,
    required this.calories,
    this.description = '',
    this.mealType = 'snack',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String().split('T')[0], // YYYY-MM-DD
      'calories': calories,
      'description': description,
      'meal_type': mealType,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory CalorieEntry.fromMap(Map<String, dynamic> map, [String? docId]) {
    return CalorieEntry(
      id: docId ?? map['id'],
      date: DateTime.parse(map['date']),
      calories: map['calories'],
      description: map['description'] ?? '',
      mealType: map['meal_type'] ?? 'snack',
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

class CalorieGoal {
  final int dailyGoal; // Target calories per day (e.g., 1800 for weight loss)
  final int maintenanceCalories; // Maintenance calories (e.g., 2300)
  final double currentWeight; // in kg
  final double targetWeight; // in kg
  final String goal; // 'lose', 'maintain', 'gain'

  CalorieGoal({
    required this.dailyGoal,
    this.maintenanceCalories = 2500,
    required this.currentWeight,
    required this.targetWeight,
    this.goal = 'lose',
  });

  Map<String, dynamic> toMap() {
    return {
      'daily_goal': dailyGoal,
      'maintenance_calories': maintenanceCalories,
      'current_weight': currentWeight,
      'target_weight': targetWeight,
      'goal': goal,
    };
  }

  factory CalorieGoal.fromMap(Map<String, dynamic> map) {
    return CalorieGoal(
      dailyGoal: map['daily_goal'],
      maintenanceCalories: map['maintenance_calories'] ?? 2500,
      currentWeight: (map['current_weight'] as num).toDouble(),
      targetWeight: (map['target_weight'] as num).toDouble(),
      goal: map['goal'] ?? 'lose',
    );
  }

  int get targetDeficit => maintenanceCalories - dailyGoal;
}
