import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/glass_container.dart';
import 'home/today_screen.dart';
import 'money/money_screen.dart';
import 'calorie/calorie_screen.dart';
import 'profile/profile_screen.dart';
import 'social/social_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'onboarding/onboarding_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_provider.dart';
import '../../data/models/user_model.dart';

class MainScaffold extends ConsumerStatefulWidget {
  const MainScaffold({super.key});

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<MainScaffold> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    final hasOnboarded = prefs.getBool('has_onboarded') ?? false;
    
    if (!hasOnboarded && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    }
  }

  final List<Widget> _screens = const [
    TodayScreen(),
    MoneyScreen(),
    CalorieScreen(),
    SocialScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Listen for new achievements
    ref.listen<AsyncValue<UserStats>>(userStatsProvider, (previous, next) {
      if (previous?.value != null && next.value != null) {
        final prevAchievements = previous!.value!.achievements;
        final nextAchievements = next.value!.achievements;
        
        if (nextAchievements.length > prevAchievements.length) {
          final newAchievement = nextAchievements.last;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              content: GlassContainer(
                padding: const EdgeInsets.all(16),
                hasHighShadow: true,
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events_rounded, color: Colors.amber, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ACHIEVEMENT UNLOCKED!', 
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppTheme.primary)),
                          Text(newAchievement.title, 
                            style: Theme.of(context).textTheme.titleLarge),
                          Text(newAchievement.description, 
                            style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
          
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: GlassContainer(
                  borderRadius: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  hasHighShadow: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _NavIcon(
                        icon: FontAwesomeIcons.house,
                        isActive: _currentIndex == 0,
                        onTap: () => setState(() => _currentIndex = 0),
                        label: 'Home',
                      ),
                      _NavIcon(
                        icon: FontAwesomeIcons.wallet,
                        isActive: _currentIndex == 1,
                        onTap: () => setState(() => _currentIndex = 1),
                        label: 'Wallet',
                      ),
                      _NavIcon(
                        icon: FontAwesomeIcons.fireFlameCurved,
                        isActive: _currentIndex == 2,
                        onTap: () => setState(() => _currentIndex = 2),
                        label: 'Stats',
                      ),
                      _NavIcon(
                        icon: FontAwesomeIcons.usersViewfinder,
                        isActive: _currentIndex == 3,
                        onTap: () => setState(() => _currentIndex = 3),
                        label: 'Social',
                      ),
                      _NavIcon(
                        icon: FontAwesomeIcons.user,
                        isActive: _currentIndex == 4,
                        onTap: () => setState(() => _currentIndex = 4),
                        label: 'Me',
                      ),
                    ],
                  ),
                ),
              ).animate().slideY(begin: 1, end: 0, duration: 600.ms, curve: Curves.easeOutCubic),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final String label;

  const _NavIcon({
    required this.icon, 
    required this.isActive, 
    required this.onTap,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: isActive ? AppTheme.primary.withValues(alpha: 0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              size: 22,
              color: isActive ? AppTheme.primary : AppTheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 4),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: isActive ? 1.0 : 0.0,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

