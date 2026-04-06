import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/calorie_provider.dart';
import '../../providers/dependency_injection.dart';
import '../../widgets/crystal_card.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/calorie_model.dart';

class CalorieScreen extends ConsumerWidget {
  const CalorieScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(calorieStatsProvider);
    final entries = ref.watch(todayCalorieEntriesProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department_rounded, color: Colors.deepOrangeAccent, size: 26),
                      const SizedBox(width: 8),
                      Text(
                        'Calorie Tracker',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => _showGoalSettings(context, ref),
                    icon: const Icon(Icons.settings, color: AppTheme.primary),
                  ),
                ],
              ),
            ),

              // Stats Cards
              stats.when(
                data: (data) => _buildStatsCards(context, data),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),

              const SizedBox(height: 20),

              // Quick Add Section
              _buildQuickAddRow(ref),

              const SizedBox(height: 20),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Today\'s Meals',
                            style: AppTheme.lightTheme.textTheme.titleLarge,
                          ),
                          IconButton(
                            onPressed: () => _addCalorieEntry(context, ref),
                            icon: const Icon(Icons.add_circle, color: AppTheme.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: entries.when(
                          data: (list) => list.isEmpty
                              ? Center(
                                  child: Text(
                                    'No entries yet\nTap + to add calories',
                                    textAlign: TextAlign.center,
                                    style: AppTheme.lightTheme.textTheme.bodyMedium,
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: list.length,
                                  itemBuilder: (context, index) {
                                    final entry = list[index];
                                    return _buildCalorieEntryCard(entry, ref);
                                  },
                                ),
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Center(child: Text('Error: $e')),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
    );
  }

  Widget _buildQuickAddRow(WidgetRef ref) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _buildQuickAddButton(ref, Icons.apple, '+100 cal', 100, 'Quick Snack'),
          const SizedBox(width: 12),
          _buildQuickAddButton(ref, Icons.lunch_dining, '+250 cal', 250, 'Light Meal'),
          const SizedBox(width: 12),
          _buildQuickAddButton(ref, Icons.dinner_dining, '+500 cal', 500, 'Heavy Meal'),
          const SizedBox(width: 12),
          _buildQuickAddButton(ref, Icons.fitness_center, '+200 cal', 200, 'Exercise Gained'),
        ],
      ),
    );
  }

  Widget _buildQuickAddButton(WidgetRef ref, IconData icon, String label, int cal, String desc) {
    return GestureDetector(
      onTap: () async {
        final entry = CalorieEntry(
          date: DateTime.now(),
          calories: cal,
          description: desc,
          mealType: 'snack',
        );
        await ref.read(calorieRepositoryProvider).addCalorieEntry(entry);
        ref.invalidate(todayCalorieEntriesProvider);
        ref.invalidate(calorieStatsProvider);
      },
      child: CrystalCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderRadius: 20,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppTheme.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context, Map<String, dynamic> data) {
    final total = data['total'] as int;
    final goal = data['goal'] as int;
    final maintenance = data['maintenance'] as int;
    final remaining = data['remaining'] as int;
    final deficit = data['deficit'] as int;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Main Calorie Circle
          CrystalCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: CircularProgressIndicator(
                        value: (total / goal).clamp(0.0, 1.0),
                        strokeWidth: 15,
                        backgroundColor: AppTheme.surfaceLow,
                        valueColor: AlwaysStoppedAnimation(
                          total <= goal ? AppTheme.primary : Colors.redAccent,
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          '$total',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary,
                          ),
                        ),
                        Text(
                          'of $goal Budget',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(context, 'Remaining', '$remaining cal', 
                      remaining >= 0 ? const Color(0xFF10B981) : Colors.redAccent),
                    _buildStatItem(context, 'Maintenance', '$maintenance cal', AppTheme.secondary),
                    _buildStatItem(context, 'Net Deficit', '$deficit cal',
                      deficit >= (maintenance - goal) ? const Color(0xFF10B981) : Colors.orangeAccent),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Weight Goal Tracking Section
          if (data['goalObj'] != null) ...[
            CrystalCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Weight Goal: ${(data['goalObj'] as CalorieGoal).goal.toUpperCase()}',
                        style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                      const Icon(Icons.flag_circle_rounded, color: AppTheme.primary),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Current: ${(data['goalObj'] as CalorieGoal).currentWeight} kg'),
                      Text('Target: ${(data['goalObj'] as CalorieGoal).targetWeight} kg'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      // For a simple progress ratio, just mapping distance to goal (this is illustrative)
                      value: ((data['goalObj'] as CalorieGoal).targetWeight > 0) 
                          ? ((data['goalObj'] as CalorieGoal).currentWeight / (data['goalObj'] as CalorieGoal).targetWeight).clamp(0.0, 1.0)
                          : 0.0,
                      minHeight: 8,
                      backgroundColor: AppTheme.surfaceLow,
                      valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.spaceGrotesk(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }

  Widget _buildCalorieEntryCard(CalorieEntry entry, WidgetRef ref) {
    final mealIconData = {
      'breakfast': Icons.free_breakfast_rounded,
      'lunch': Icons.lunch_dining_rounded,
      'dinner': Icons.dinner_dining_rounded,
      'snack': Icons.cookie_rounded,
    };
    final mealColor = {
      'breakfast': Colors.orangeAccent,
      'lunch': Colors.greenAccent.shade700,
      'dinner': Colors.deepPurpleAccent,
      'snack': Colors.blueAccent,
    };
    final icon = mealIconData[entry.mealType] ?? Icons.restaurant_rounded;
    final iconColor = mealColor[entry.mealType] ?? AppTheme.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CrystalCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.description.isNotEmpty ? entry.description : entry.mealType.toUpperCase(),
                    style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${entry.calories} calories',
                    style: AppTheme.lightTheme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () async {
              if (entry.id != null) {
                await ref.read(calorieRepositoryProvider).deleteCalorieEntry(entry.id!);
                ref.invalidate(todayCalorieEntriesProvider);
                ref.invalidate(calorieStatsProvider);
              }
            },
          ),
        ],
      ),
      ),
    );
  }

  void _addCalorieEntry(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddCalorieSheet(ref: ref),
    );
  }

  void _showGoalSettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => CalorieGoalSheet(ref: ref),
    );
  }
}

// Add Calorie Entry Sheet
class AddCalorieSheet extends StatefulWidget {
  final WidgetRef ref;
  const AddCalorieSheet({super.key, required this.ref});

  @override
  State<AddCalorieSheet> createState() => _AddCalorieSheetState();
}

class _AddCalorieSheetState extends State<AddCalorieSheet> {
  final _caloriesController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedMealType = 'breakfast';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Add Calories', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          
          TextField(
            controller: _caloriesController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Calories',
              border: OutlineInputBorder(),
              hintText: 'e.g., 350',
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
              hintText: 'e.g., Chicken Salad',
            ),
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            initialValue: _selectedMealType,
            decoration: const InputDecoration(
              labelText: 'Meal Type',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'breakfast', child: Text('Breakfast')),
              DropdownMenuItem(value: 'lunch', child: Text('Lunch')),
              DropdownMenuItem(value: 'dinner', child: Text('Dinner')),
              DropdownMenuItem(value: 'snack', child: Text('Snack')),
            ],
            onChanged: (value) => setState(() => _selectedMealType = value!),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: () async {
                if (_caloriesController.text.isEmpty) return;

                final entry = CalorieEntry(
                  date: DateTime.now(),
                  calories: int.parse(_caloriesController.text),
                  description: _descriptionController.text,
                  mealType: _selectedMealType,
                );

                await widget.ref.read(calorieRepositoryProvider).addCalorieEntry(entry);
                widget.ref.invalidate(todayCalorieEntriesProvider);
                widget.ref.invalidate(calorieStatsProvider);
                
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Add Entry'),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Calorie Goal Settings Sheet
class CalorieGoalSheet extends StatefulWidget {
  final WidgetRef ref;
  const CalorieGoalSheet({super.key, required this.ref});

  @override
  State<CalorieGoalSheet> createState() => _CalorieGoalSheetState();
}

class _CalorieGoalSheetState extends State<CalorieGoalSheet> {
  final _dailyGoalController = TextEditingController(text: '2000');
  final _maintenanceController = TextEditingController(text: '2500');
  final _currentWeightController = TextEditingController(text: '70.0');
  final _targetWeightController = TextEditingController(text: '65.0');
  String _selectedGoal = 'lose';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Calorie Goal', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          
          TextField(
            controller: _dailyGoalController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Target Daily Intake',
              border: OutlineInputBorder(),
              hintText: '2000',
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _maintenanceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Maintenance Calories (TDEE)',
              border: OutlineInputBorder(),
              hintText: '2500',
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _currentWeightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Current Weight (kg)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _targetWeightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Target Weight (kg)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            initialValue: _selectedGoal,
            decoration: const InputDecoration(
              labelText: 'Goal',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'lose', child: Text('Lose Weight')),
              DropdownMenuItem(value: 'maintain', child: Text('Maintain Weight')),
              DropdownMenuItem(value: 'gain', child: Text('Gain Weight')),
            ],
            onChanged: (value) => setState(() => _selectedGoal = value!),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: () async {
                final goal = CalorieGoal(
                  dailyGoal: int.parse(_dailyGoalController.text),
                  maintenanceCalories: int.parse(_maintenanceController.text),
                  currentWeight: double.parse(_currentWeightController.text),
                  targetWeight: double.parse(_targetWeightController.text),
                  goal: _selectedGoal,
                );

                await widget.ref.read(calorieRepositoryProvider).setCalorieGoal(goal);
                widget.ref.invalidate(calorieGoalProvider);
                widget.ref.invalidate(calorieStatsProvider);
                
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Save Goal'),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
