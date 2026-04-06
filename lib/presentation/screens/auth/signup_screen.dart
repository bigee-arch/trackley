import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/dependency_injection.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/glass_container.dart';
import '../../../data/models/user_model.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _usernameController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  int _selectedIconIndex = 0;

  final List<IconData> _avatarIcons = [
    Icons.person,
    Icons.account_circle,
    Icons.emoji_emotions,
    Icons.face,
    Icons.sentiment_satisfied_alt,
    Icons.sentiment_very_satisfied,
    Icons.mood,
    Icons.stars,
    Icons.rocket_launch,
    Icons.favorite,
    Icons.pets,
    Icons.sports_esports,
  ];

  Future<void> _signup() async {
    if (_usernameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(content: Text("Please enter a username"), backgroundColor: Colors.orange),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(content: Text("Passwords do not match"), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Create Firebase account
      await ref.read(authRepositoryProvider).signUpWithEmailAndPassword(
            _emailController.text.trim(),
            _passwordController.text.trim(),
          );
      
      // Save username and icon to Firestore
      final uid = ref.read(authRepositoryProvider).currentUserId;
      if (uid != null) {
        await ref.read(userRepositoryProvider).createUser(
          UserStats(
            id: uid, 
            displayName: _usernameController.text.trim(),
            lastActiveDate: DateTime.now().toIso8601String(),
          ),
        );
        
        // Save selected icon index to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_icon_index', _selectedIconIndex);
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        String message = e.toString();
        if (message.contains('configuration-not-found')) {
          message = "⚠️ Firebase Auth not enabled!\n\n"
                    "Go to Firebase Console > Authentication > Sign-in method\n"
                    "and enable 'Email/Password'.";
        } else if (message.contains('email-already-in-use')) {
          message = "This email is already registered. Try logging in.";
        } else if (message.contains('weak-password')) {
          message = "Password is too weak.";
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message), 
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 8),
            action: SnackBarAction(label: 'OK', onPressed: () {}, textColor: Colors.white),
          ),
        );
      }
    } finally {
     if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
      ),
      body: Stack(
        children: [
          // Dynamic Background
          Container(
            decoration: const BoxDecoration(
              gradient: AppGradients.primary,
            ),
          ),
          
          Center(
            child:  SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_add_outlined, size: 60, color: Colors.white),
                  const SizedBox(height: 16),
                  Text(
                    'Join Trackley',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                   const SizedBox(height: 8),
                  const Text(
                    'Begin your journey today.',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 32),
                  
                  GlassContainer(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Icon Selection
                        const Text('Choose Your Avatar', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 80,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _avatarIcons.length,
                            itemBuilder: (context, index) {
                              final isSelected = _selectedIconIndex == index;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedIconIndex = index),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 6),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isSelected 
                                        ? Colors.white.withValues(alpha: 0.3) 
                                        : Colors.white.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                    border: isSelected 
                                        ? Border.all(color: Colors.white, width: 2) 
                                        : null,
                                  ),
                                  child: Icon(
                                    _avatarIcons[index], 
                                    color: Colors.white, 
                                    size: 32,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Username Field
                        TextField(
                          controller: _usernameController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Username',
                            labelStyle: const TextStyle(color: Colors.white70),
                            prefixIcon: const Icon(Icons.person_outline, color: Colors.white70),
                             enabledBorder: OutlineInputBorder(
                               borderSide:  BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                               borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.white),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        TextField(
                          controller: _emailController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Email',
                            labelStyle: const TextStyle(color: Colors.white70),
                            prefixIcon: const Icon(Icons.email_outlined, color: Colors.white70),
                             enabledBorder: OutlineInputBorder(
                               borderSide:  BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                               borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.white),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: const TextStyle(color: Colors.white70),
                            prefixIcon: const Icon(Icons.lock_outline, color: Colors.white70),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                color: Colors.white70,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                             enabledBorder: OutlineInputBorder(
                               borderSide:  BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                               borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.white),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            labelStyle: const TextStyle(color: Colors.white70),
                            prefixIcon: const Icon(Icons.lock_reset, color: Colors.white70),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                color: Colors.white70,
                              ),
                              onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                            ),
                             enabledBorder: OutlineInputBorder(
                               borderSide:  BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                               borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.white),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: FilledButton(
                            onPressed: _isLoading ? null : _signup,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppTheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: _isLoading 
                                ? const CircularProgressIndicator()
                                : const Text('Create Account', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
