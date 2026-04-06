import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/user_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/dependency_injection.dart';
import 'edit_profile_screen.dart';
import '../../widgets/crystal_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userStatsAsync = ref.watch(userStatsProvider);

    return Scaffold(
      body: userStatsAsync.when(
        data: (stats) {
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                stretch: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 60),
                        FutureBuilder<int>(
                          future: SharedPreferences.getInstance().then((prefs) => prefs.getInt('user_icon_index') ?? 0),
                          builder: (context, snapshot) {
                            final iconIndex = snapshot.data ?? 0;
                            final avatarIcons = [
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

                            // iOS-safe profile image loading
                            ImageProvider? profileImg;
                            if (stats.profileImage != null) {
                              final imgPath = stats.profileImage!;
                              if (imgPath.startsWith('http')) {
                                profileImg = NetworkImage(imgPath);
                              } else {
                                final f = File(imgPath);
                                if (f.existsSync()) profileImg = FileImage(f);
                              }
                            }

                            return CircleAvatar(
                              radius: 50,
                              backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
                              backgroundImage: profileImg,
                              child: profileImg == null
                                  ? Icon(avatarIcons[iconIndex],
                                      size: 50, color: Theme.of(context).colorScheme.primary)
                                  : null,
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        Text(
                          stats.displayName,
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          'Level ${stats.level} Hero',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // XP progress bar
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: (stats.xp % 200) / 200,
                                    minHeight: 7,
                                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
                                    valueColor: AlwaysStoppedAnimation(
                                        Theme.of(context).colorScheme.primary),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${stats.xp % 200} / 200 XP to Lvl ${stats.level + 1}',
                                  style: TextStyle(
                                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5), fontSize: 11),
                                ),
                              ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      ref.watch(themeProvider) == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit, color: Theme.of(context).colorScheme.onSurface),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const EditProfileScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              // Removed debug connection status bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle(context, 'Progress'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              context,
                              'Current Streak',
                              '${stats.currentStreak}',
                              FontAwesomeIcons.fire,
                              Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              context,
                              'Best Streak',
                              '${stats.longestStreak}',
                              FontAwesomeIcons.trophy,
                              Colors.amber,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              context,
                              'Total Habits',
                              '${stats.totalHabitsCompleted}',
                              FontAwesomeIcons.checkDouble,
                              Colors.green,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              context,
                              'Coins',
                              '${stats.coins}',
                              FontAwesomeIcons.coins,
                              Colors.purple,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      _buildSectionTitle(context, 'Achievements'),
                      const SizedBox(height: 16),
                      if (stats.achievements.isEmpty)
                        const Center(child: Text('No achievements yet. Keep going!', style: TextStyle(color: Colors.grey))),
                      ...stats.achievements.map((achievement) => _buildAchievementTile(
                        context,
                        achievement.title,
                        achievement.description,
                        _getAchievementIcon(achievement.icon),
                        Colors.blue,
                        true,
                      )),
                      
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 16),
                      
                      // Logout Option
                      ListTile(
                        leading: const Icon(Icons.logout, color: Colors.redAccent),
                        title: const Text('Sign Out', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                        onTap: () async {
                           await ref.read(authRepositoryProvider).signOut();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  IconData _getAchievementIcon(String iconStr) {
    switch (iconStr) {
      case '🎯': return Icons.track_changes;
      case '🚀': return Icons.rocket_launch;
      case '🦁': return Icons.catching_pokemon;
      default: return Icons.stars;
    }
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value,
      IconData icon, Color color) {
    return CrystalCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementTile(BuildContext context, String title,
      String subtitle, IconData icon, Color color, bool unlocked) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CrystalCard(
        padding: EdgeInsets.zero,
        child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: unlocked ? color.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: unlocked ? color : Colors.grey,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: unlocked ? null : Colors.grey,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: unlocked ? null : Colors.grey,
          ),
        ),
        trailing: unlocked
            ? Icon(Icons.check_circle, color: color)
            : const Icon(Icons.lock, color: Colors.grey),
      ),
      ),
    );
  }
}
