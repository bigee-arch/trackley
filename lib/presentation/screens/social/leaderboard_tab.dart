import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/dependency_injection.dart';
import '../../../data/models/user_model.dart'; // Import model

final leaderboardProvider = FutureProvider<List<UserStats>>((ref) async {
    return ref.read(userRepositoryProvider).getLeaderboard();
});

class LeaderboardTab extends ConsumerWidget {
  const LeaderboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(leaderboardProvider);

    return leaderboardAsync.when(
      data: (users) {
         if (users.isEmpty) return const Center(child: Text("No data yet."));
         
         return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final rank = index + 1;
              final isTop3 = rank <= 3;
              
              return Card(
                elevation: isTop3 ? 4 : 0,
                color: isTop3 ? Theme.of(context).cardTheme.color : Colors.transparent,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircleAvatar(
                        backgroundColor: isTop3 ? AppTheme.primary : Colors.grey[300],
                        child: Text(user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white)),
                      ),
                      if (rank == 1)
                        const Positioned(top: -4, right: -4, child: Icon(FontAwesomeIcons.crown, size: 16, color: Colors.amber)),
                    ],
                  ),
                  title: Text(user.displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Text('${user.xp} XP', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.secondary)),
                  subtitle: Text('Rank #$rank'),
                ),
              );
            },
          );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
    );
  }
}
