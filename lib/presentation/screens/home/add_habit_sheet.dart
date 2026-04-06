import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/habit_provider.dart';
import '../../../data/models/habit_model.dart';
import '../../../core/services/notification_service.dart';

class AddHabitSheet extends ConsumerStatefulWidget {
  const AddHabitSheet({super.key});

  @override
  ConsumerState<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends ConsumerState<AddHabitSheet> with TickerProviderStateMixin {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  // Defaults
  int _selectedColor = 0xFF6B4EFF; // Primary
  int _selectedIcon = 0xE1E1; // Icons.run_circle
  String _frequency = 'daily'; // 'daily' | 'weekly'
  String _category = 'Health'; // New: Category picker
  TimeOfDay? _reminderTime;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<Color> _colors = const [
    Color(0xFF6B4EFF), // Index 0 (Primary)
    Color(0xFFFF6B6B), // Red
    Color(0xFF4ECDC4), // Teal
    Color(0xFFFFD166), // Yellow
    Color(0xFF06D6A0), // Green
    Color(0xFF118AB2), // Blue
  ];

  final List<IconData> _icons = [
    Icons.run_circle,
    Icons.book,
    Icons.water_drop,
    Icons.fitness_center,
    Icons.code,
    Icons.bed,
    Icons.money,
    Icons.music_note,
    Icons.computer,
    Icons.brush,
  ];

  final List<String> _categories = [
    'Health', 'Productivity', 'Fitness', 'Learning', 'Finance', 'Creative'
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _pickReminderTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.fromSeed(seedColor: Color(_selectedColor)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Habit name cannot be empty!';
    }
    if (value.trim().length < 3) {
      return 'Habit name must be at least 3 characters!';
    }
    return null;
  }

  void _save() async {
    final titleText = _titleController.text.trim();
    if (_validateTitle(titleText) != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_validateTitle(titleText)!),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Check for duplicates to prevent cheating
    final existingHabits = ref.read(habitsProvider).value ?? [];
    final isDuplicate = existingHabits.any(
      (h) => h.title.trim().toLowerCase() == titleText.toLowerCase()
    );
    
    if (isDuplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This habit already exists!'), backgroundColor: Colors.orange),
      );
      return;
    }

    final habit = Habit(
      title: titleText,
      description: _descController.text.trim(),
      color: _selectedColor,
      iconCode: _selectedIcon,
      frequencyType: _frequency,

      createdAt: DateTime.now(),
      frequencyDays: _frequency == 'daily' ? '1,2,3,4,5,6,7' : '',
      reminderTime: _reminderTime != null 
          ? '${_reminderTime!.hour.toString().padLeft(2, '0')}:${_reminderTime!.minute.toString().padLeft(2, '0')}'
          : null,
    );

    // We don't await the full save to keep UI snappy.
    // Firestore handles the persistence and sync in the background.
    ref.read(habitsProvider.notifier).addHabit(habit).then((id) {
        // Schedule notification once we have the ID (which is generated immediately)
        if (_reminderTime != null) {
            NotificationService().scheduleDailyNotification(
                id: id,
                title: '⏰ $titleText',
                body: 'Time to complete your ${_category.toLowerCase()} habit!',
                time: _reminderTime!,
            );
        }
    });
    
    // Refresh today list (though the stream should handle this, 
    // invalidating can help clear any stale logic-based filters)
    ref.invalidate(todaysHabitsProvider); 
    
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20, // Add extra padding
              left: 20,
              right: 20,
              top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.add_circle_outline, color: Color(_selectedColor), size: 28),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Create New Habit', style: theme.textTheme.headlineSmall)),
                ],
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Habit Name *',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  hintText: 'e.g. Morning Run',
                  prefixIcon: const Icon(Icons.edit_outlined),
                ),
                validator: _validateTitle,
                autovalidateMode: AutovalidateMode.onUserInteraction,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Description (Optional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  hintText: 'What, when, how?',
                  prefixIcon: const Icon(Icons.description_outlined),
                ),
              ),
              const SizedBox(height: 20),

              // Category Picker - New!
              const Text('Category', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = cat == _category;
                    return GestureDetector(
                      onTap: () => setState(() => _category = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? Color(_selectedColor).withValues(alpha: 0.2) : Colors.transparent,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: isSelected ? Color(_selectedColor) : Colors.grey.shade300,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Color(_selectedColor) : null,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Color Picker
              const Text('Color', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SizedBox(
                height: 50,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _colors.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final c = _colors[index];
                    final isSelected = c.toARGB32() == _selectedColor;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = c.toARGB32()),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Colors.black, width: 3)
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: Colors.white, size: 20)
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Icon Picker
              const Text('Icon', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SizedBox(
                height: 60,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _icons.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final icon = _icons[index];
                    final isSelected = icon.codePoint == _selectedIcon;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedIcon = icon.codePoint),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Color(_selectedColor).withValues(alpha: 0.2)
                              : theme.cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected
                              ? Border.all(color: Color(_selectedColor), width: 2)
                              : Border.all(color: Colors.grey.shade300),
                        ),
                        child: Icon(icon,
                            color:
                                isSelected ? Color(_selectedColor) : Colors.grey),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),
              
              // Frequency Picker - New!
              const Text('Frequency', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'daily', label: Text('Daily')),
                  ButtonSegment(value: 'weekly', label: Text('Weekly')),
                ],
                selected: {_frequency},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _frequency = newSelection.first;
                  });
                },
              ),

              const SizedBox(height: 20),
              
              // Reminder Time Picker
              Semantics(
                label: 'Set daily reminder time',
                child: OutlinedButton.icon(
                  onPressed: _pickReminderTime,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(
                    _reminderTime != null
                        ? 'Reminder: ${_reminderTime!.format(context)}'
                        : 'Set Reminder (Optional)',
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('Create Habit'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(_selectedColor),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
