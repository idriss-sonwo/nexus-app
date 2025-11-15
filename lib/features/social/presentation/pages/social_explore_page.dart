import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/social_user_model.dart';
import '../../data/services/social_service.dart';

class SocialExplorePage extends StatefulWidget {
  const SocialExplorePage({super.key});

  @override
  State<SocialExplorePage> createState() => _SocialExplorePageState();
}

class _SocialExplorePageState extends State<SocialExplorePage> {
  late Stream<List<SocialUserModel>> _usersStream;

  @override
  void initState() {
    super.initState();
    _usersStream = SocialService.streamAllUsers();
  }

  Future<void> _toggleFollow(SocialUserModel currentUser, SocialUserModel targetUser) async {
    await SocialService.toggleFollow(currentUser, targetUser);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SocialUserModel>>(
      stream: _usersStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final users = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            final currentUserId = "CURRENT_USER_ID"; // Remplacer par l'ID courant
            final isFollowing = user.isFollowing(currentUserId);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  radius: 26,
                  backgroundImage: NetworkImage(user.avatarUrl),
                ),
                title: Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  isFollowing ? "Abonné" : "Découvre ce profil",
                  style: TextStyle(
                    color: isFollowing ? Colors.greenAccent : Colors.white54,
                  ),
                ),
                trailing: ElevatedButton(
                  onPressed: () => _toggleFollow(users.first, user),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFollowing ? Colors.redAccent : Colors.cyanAccent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(isFollowing ? 'Unfollow' : 'Follow'),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
