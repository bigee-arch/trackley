import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../data/models/habit_model.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final bool isCompleted;
  final VoidCallback onToggle;

  const HabitCard({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(habit.color);
    final hasStreak = habit.currentStreak > 0;
    final hasReminder = habit.reminderTime != null && habit.reminderTime!.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCompleted
              ? color.withValues(alpha: 0.5)
              : theme.colorScheme.outline.withValues(alpha: 0.08),
          width: isCompleted ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Left color accent bar
              Container(
                width: 5,
                decoration: BoxDecoration(
                  color: isCompleted ? color.withValues(alpha: 0.4) : color,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                  ),
                ),
              ),

              // Main content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14),
                  child: Row(
                    children: [
                      // Icon box
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? color.withValues(alpha: 0.1)
                              : color.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          IconData(habit.iconCode, fontFamily: 'MaterialIcons'),
                          color: isCompleted
                              ? color.withValues(alpha: 0.5)
                              : color,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Text & badges
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              habit.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: isCompleted
                                    ? theme.disabledColor
                                    : null,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (habit.description.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  habit.description,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.hintColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            const SizedBox(height: 6),

                            // Badges row
                            Row(
                              children: [
                                if (hasStreak) ...[
                                  _Badge(
                                    icon: Icons.local_fire_department_rounded,
                                    label: '${habit.currentStreak}d',
                                    color: Colors.orange,
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                if (hasReminder)
                                  _Badge(
                                    icon: Icons.alarm_rounded,
                                    label: habit.reminderTime!,
                                    color: color,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Completion toggle
                      GestureDetector(
                        onTap: onToggle,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutBack,
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            gradient: isCompleted
                                ? LinearGradient(
                                    colors: [color, color.withValues(alpha: 0.7)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isCompleted ? null : Colors.transparent,
                            border: Border.all(
                              color: isCompleted
                                  ? color
                                  : theme.colorScheme.outline
                                      .withValues(alpha: 0.4),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: isCompleted
                              ? const Icon(Icons.check_rounded,
                                      size: 20, color: Colors.white)
                                  .animate()
                                  .scale(
                                      begin: const Offset(0.4, 0.4),
                                      end: const Offset(1, 1),
                                      duration: 250.ms,
                                      curve: Curves.elasticOut)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.06, end: 0, duration: 300.ms);
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _Badge({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
