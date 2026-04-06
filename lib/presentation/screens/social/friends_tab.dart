import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/dependency_injection.dart';
import '../../../data/models/user_model.dart';

final friendRequestsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  return ref.read(userRepositoryProvider).getFriendRequests();
});

final friendsProvider = FutureProvider<List<UserStats>>((ref) {
  return ref.read(userRepositoryProvider).getFriends();
});

class FriendsTab extends ConsumerStatefulWidget {
  const FriendsTab({super.key});

  @override
  ConsumerState<FriendsTab> createState() => _FriendsTabState();
}

class _FriendsTabState extends ConsumerState<FriendsTab> {
  final _emailController = TextEditingController();
  bool _isSearching = false;

  Future<void> _sendRequest() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    setState(() => _isSearching = true);
    try {
      final currentUid = ref.read(authRepositoryProvider).currentUserId!;
      await ref.read(userRepositoryProvider).sendFriendRequest(currentUid, email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Friend request sent!'), backgroundColor: Colors.green),
        );
        _emailController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(friendRequestsProvider);
    final friendsAsync = ref.watch(friendsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search/Add
          const Text('Find Friends', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    hintText: 'Enter email address...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _isSearching 
                ? const CircularProgressIndicator()
                : IconButton.filled(
                    onPressed: _sendRequest,
                    icon: const Icon(Icons.person_add),
                  ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Requests
          requestsAsync.when(
            data: (requests) {
              if (requests.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Friend Requests (${requests.length})', 
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
                  const SizedBox(height: 8),
                  ...requests.map((req) => Card(
                    child: ListTile(
                      title: Text(req['from_name'] ?? 'Unknown'),
                      subtitle: const Text('wants to be your friend'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.check, color: Colors.green),
                            onPressed: () async {
                              await ref.read(userRepositoryProvider).acceptFriendRequest(req['from_id']);
                              ref.invalidate(friendRequestsProvider);
                              ref.invalidate(friendsProvider);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () {
                              // Decline friend request stub
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Friend request declined!'))
                              );
                              ref.invalidate(friendRequestsProvider);
                            },
                          ),
                        ],
                      ),
                    ),
                  )),
                  const SizedBox(height: 24),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // Friends List
          const Text('Your Friends', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          friendsAsync.when(
            data: (friends) {
              if (friends.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text('You haven\'t added any friends yet.', style: TextStyle(color: Colors.grey)),
                  ),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: friends.length,
                itemBuilder: (context, index) {
                  final friend = friends[index];
                  return ListTile(
                    leading: CircleAvatar(
                      child: Text(friend.displayName[0].toUpperCase()),
                    ),
                    title: Text(friend.displayName),
                    subtitle: Text('Level ${friend.level}'),
                    trailing: Text('${friend.xp} XP', style: const TextStyle(fontWeight: FontWeight.bold)),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error loading friends: $e')),
          ),
        ],
      ),
    );
  }
}
