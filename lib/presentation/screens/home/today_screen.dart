import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/habit_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/calorie_provider.dart';
import '../../providers/dependency_injection.dart';
import '../../../data/models/habit_model.dart';
import '../../widgets/crystal_card.dart';
import 'add_habit_sheet.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(todaysHabitsProvider);
    final userStatsAsync = ref.watch(userStatsProvider);
    final calorieStatsAsync = ref.watch(calorieStatsProvider);

    final stats = userStatsAsync.value;
    final habits = habitsAsync.value ?? [];
    
    // XP Calculation
    const int nextLevelXp = 200;
    final int currentXp = stats?.xp ?? 0;
    final double xpProgress = (currentXp % nextLevelXp) / nextLevelXp;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // --- PRISMATIC HEADER (Crystal Clarity Style) ---
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.9),
            elevation: 0,
            scrolledUnderElevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                ),
                child: Stack(
                  children: [
                    // Top Prismatic Glow
                    Positioned(
                      top: -50,
                      right: -50,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.04),
                        ),
                      ),
                    ),
                     
                    // Header Content
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 60, 20, 8),
                      child: ClipRect(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _greeting(),
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                      Text(
                                        stats?.displayName ?? 'Hero',
                                        style: Theme.of(context).textTheme.headlineMedium,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                _ProfileBadge(level: stats?.level ?? 1),
                              ],
                            ),
                            const SizedBox(height: 16),
                            
                            // GAMIFICATION HUD (Integrated XP Bar)
                            CrystalCard(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Text('LVL ${stats?.level ?? 1}', style: Theme.of(context).textTheme.labelSmall),
                                      const Spacer(),
                                      Text('${currentXp % nextLevelXp} / $nextLevelXp XP', style: Theme.of(context).textTheme.labelSmall),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: xpProgress,
                                      minHeight: 5,
                                      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
                                      valueColor: AlwaysStoppedAnimation(Theme.of(context).colorScheme.primary),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _MiniStat(icon: Icons.local_fire_department_rounded, label: '${stats?.currentStreak ?? 0}d Streak', color: Colors.orange),
                                      Consumer(
                                        builder: (context, ref, child) {
                                          ref.watch(moneyRepositoryProvider);
                                          const balance = 0.0; // Placeholder until getBalance implemented
                                          return _MiniStat(icon: Icons.monetization_on_rounded, label: 'Rs. ${balance.toStringAsFixed(0)}', color: Colors.amber);
                                        },
                                      ),
                                      _MiniStat(icon: Icons.bolt_rounded, label: '${stats?.xp ?? 0} XP', color: Theme.of(context).colorScheme.primary),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // --- MAIN CONTENT ---
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Health Hub Summary
                  Text('Core Progress', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CrystalCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Calories', style: Theme.of(context).textTheme.labelLarge),
                              const SizedBox(height: 12),
                              calorieStatsAsync.when(
                                data: (data) {
                                  final total = data['total'] as int;
                                  return Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          '$total',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.spaceGrotesk(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text('kcal', style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  );
                                },
                                loading: () => const SizedBox(height: 24),
                                error: (_, __) => const Text('Error'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CrystalCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Finance', style: Theme.of(context).textTheme.labelLarge),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Consumer(
                                    builder: (context, ref, child) {
                                      ref.watch(moneyRepositoryProvider);
                                      const balance = 0.0; // Placeholder
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Rs. ${balance.toStringAsFixed(0)}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                                          Text('Balance', style: Theme.of(context).textTheme.bodySmall),
                                        ],
                                      );
                                    },
                                  ),
                                  const Spacer(),
                                  Icon(Icons.show_chart_rounded, color: Theme.of(context).colorScheme.secondary, size: 20),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Text("Today's Habits", style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      Text('${habits.where((h) => h.isCompleted).length}/${habits.length}', style: Theme.of(context).textTheme.labelLarge),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // --- HABIT LIST ---
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: habitsAsync.when(
              data: (items) {
                if (items.isEmpty) return const _NoHabitsPlaceholder();
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = items[index];
                      return Dismissible(
                        key: ValueKey('habit_${item.habit.id}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
                        ),
                        confirmDismiss: (direction) async {
                          return await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Habit'),
                              content: Text('Are you sure you want to delete "${item.habit.title}"?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          ) ?? false;
                        },
                        onDismissed: (direction) {
                          if (item.habit.id != null) {
                            ref.read(todaysHabitsProvider.notifier).deleteHabit(item.habit.id!);
                          }
                        },
                        child: _CrystalHabitTile(
                          habit: item.habit, 
                          isCompleted: item.isCompleted,
                          onToggle: () => ref.read(todaysHabitsProvider.notifier).toggleHabit(item.habit, item.isCompleted),
                        ),
                      );
                    },
                    childCount: items.length,
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
              error: (e, _) => SliverToBoxAdapter(child: Text('Error: $e')),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_habit_fab',
        onPressed: () => showModalBottomSheet(
          context: context, 
          isScrollControlled: true, 
          backgroundColor: Colors.transparent,
          builder: (_) => const AddHabitSheet(),
        ),
        label: const Text('Add Habit'),
        icon: const Icon(Icons.add, size: 32),
      ),
    );
  }
}

// --- SUB-COMPONENTS (Crystal Clarity Style) ---

class _ProfileBadge extends StatelessWidget {
  final int level;
  const _ProfileBadge({required this.level});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2), width: 2),
      ),
      child: CircleAvatar(
        radius: 22,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
        child: Text('$level', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _MiniStat({required this.icon, required this.label, required this.color});
  
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _NoHabitsPlaceholder extends StatelessWidget {
  const _NoHabitsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(Icons.today_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No habits for today!', style: TextStyle(fontSize: 18, color: Colors.grey)),
            Text('Tap + to create your first habit.', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _CrystalHabitTile extends StatelessWidget {
  final Habit habit; 
  final bool isCompleted;
  final VoidCallback onToggle;

  const _CrystalHabitTile({
    required this.habit, 
    required this.isCompleted,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CrystalCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isCompleted ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1) : Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isCompleted ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    label: '${isCompleted ? "Completed" : "Pending"} habit: ${habit.title}',
                    child: Text(
                      habit.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                        color: isCompleted ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4) : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Semantics(
                    label: '${habit.currentStreak} day streak',
                    child: Text('${habit.currentStreak} day streak 🔥', style: Theme.of(context).textTheme.labelSmall),
                  ),
                ],
              ),
            ),
            Semantics(
              label: 'Toggle habit ${habit.title} completion',
              child: IconButton(
                onPressed: onToggle,
                icon: Icon(
                  isCompleted ? Icons.check_circle : Icons.add_circle_outline,
                  color: isCompleted ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
                  size: 28,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
