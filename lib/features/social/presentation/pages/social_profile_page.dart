import 'package:flutter/material.dart';
import '../../data/models/social_user_model.dart';
import '../../data/models/post_model.dart';
import '../../data/services/social_service.dart';

class SocialProfilePage extends StatefulWidget {
  final SocialUserModel user;
  const SocialProfilePage({super.key, required this.user});

  @override
  State<SocialProfilePage> createState() => _SocialProfilePageState();
}

class _SocialProfilePageState extends State<SocialProfilePage> {
  late Stream<SocialUserModel> _userStream;
  late Stream<List<PostModel>> _postsStream;

  @override
  void initState() {
    super.initState();
    _userStream = SocialService.streamUser(widget.user.id);
    _postsStream = SocialService.streamUserPosts(widget.user.id);
  }

  Widget _buildStat(String label, int value) {
    return Column(
      children: [
        Text(value.toString(), style: const TextStyle(color: Colors.cyanAccent, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SocialUserModel>(
      stream: _userStream,
      builder: (context, snapshotUser) {
        if (!snapshotUser.hasData) return const Center(child: CircularProgressIndicator());
        final user = snapshotUser.data!;

        return Scaffold(
          backgroundColor: const Color(0xFF0A0A0F),
          appBar: AppBar(
            title: Text(user.name, style: const TextStyle(color: Colors.white)),
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundImage: user.avatarUrl.isNotEmpty ? NetworkImage(user.avatarUrl) : null,
                  child: user.avatarUrl.isEmpty ? const Icon(Icons.person, size: 60, color: Colors.white70) : null,
                ),
                const SizedBox(height: 12),
                Text(user.name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStat("Posts", 0), // À remplacer par la longueur du stream posts
                    _buildStat("Abonnés", user.followers.length),
                    _buildStat("Abonnements", user.following.length),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyanAccent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  ),
                  child: const Text("Modifier le profil", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 30),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Publications", style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 12),
                StreamBuilder<List<PostModel>>(
                  stream: _postsStream,
                  builder: (context, snapshotPosts) {
                    if (!snapshotPosts.hasData) return const Center(child: CircularProgressIndicator());
                    final posts = snapshotPosts.data!;
                    return ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Text(post.content, style: const TextStyle(color: Colors.white, fontSize: 16)),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
