import 'package:flutter/material.dart';
import '../../screens/main_scaffold.dart';
import '../../../core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      'title': 'Welcome to Trackley',
      'body': 'Gamify your habits and level up your life!',
    },
    {
      'title': 'Track Your Habits',
      'body': 'Stay consistent and build streaks to earn XP.',
    },
    {
      'title': 'Compete with Friends',
      'body': 'Climb the leaderboard and challenge your friends.',
    },
  ];

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_onboarded', true);
    
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScaffold()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              return Container(
                padding: const EdgeInsets.all(40),
                decoration: const BoxDecoration(
                  gradient: AppGradients.primary,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Illustration placeholder
                    const CircleAvatar(
                      radius: 80,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.rocket_launch, size: 80, color: Colors.white),
                    ),
                    const SizedBox(height: 40),
                    Text(
                      _pages[index]['title']!,
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _pages[index]['body']!,
                      style: const TextStyle(
                         color: Colors.white70,
                         fontSize: 18,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == index ? Colors.white : Colors.white38,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
             bottom: 40,
             right: 20,
             child: FloatingActionButton(
                onPressed: () {
                    if (_currentPage == _pages.length - 1) {
                        _finishOnboarding();
                    } else {
                        _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                    }
                },
                child: Icon(_currentPage == _pages.length - 1 ? Icons.check : Icons.arrow_forward),
             ),
          )
        ],
      ),
    );
  }
}
