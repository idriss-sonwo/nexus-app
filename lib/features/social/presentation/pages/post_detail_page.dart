// lib/features/social/presentation/pages/post_detail_page.dart
import 'package:flutter/material.dart';
import 'package:nexus/features/social/data/models/post_model.dart';
import 'package:nexus/features/social/data/services/social_service.dart';

class PostDetailPage extends StatefulWidget {
  final PostModel post;

  const PostDetailPage({super.key, required this.post});

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  final TextEditingController _commentController = TextEditingController();
  bool isUpdating = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PostModel>(
      stream: SocialService.streamPost(widget.post.id), // 👈 écoute Firestore
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            backgroundColor: Color(0xFF0A0A0F),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final post = snapshot.data!;

        return Scaffold(
          backgroundColor: const Color(0xFF0A0A0F),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text(
              "Détails du post",
              style: TextStyle(color: Colors.white),
            ),
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // 👤 Auteur
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundImage: NetworkImage(post.author.avatarUrl),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          post.author.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 💬 Contenu
                    Text(
                      post.content,
                      style:
                      const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 20),

                    // ❤️ Likes / 🔄 Share
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () async {
                                await SocialService.toggleLike(
                                    post, !post.isLiked);
                              },
                              icon: Icon(
                                post.isLiked
                                    ? Icons.favorite
                                    : Icons.favorite_border_outlined,
                                color: post.isLiked
                                    ? Colors.pinkAccent
                                    : Colors.white,
                              ),
                            ),
                            Text(
                              '${post.likes} likes',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () {},
                          icon:
                          const Icon(Icons.share, color: Colors.white70),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white24),
                    const SizedBox(height: 8),

                    // 💬 Liste des commentaires
                    if (post.comments.isEmpty)
                      const Text(
                        "Aucun commentaire pour le moment...",
                        style: TextStyle(color: Colors.white38),
                      )
                    else
                      ...post.comments.map(
                            (comment) => Padding(
                          padding:
                          const EdgeInsets.symmetric(vertical: 6.0),
                          child: Row(
                            children: [
                              const Icon(Icons.comment,
                                  color: Colors.white54, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  comment,
                                  style: const TextStyle(
                                      color: Colors.white70),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // 📝 Champ de saisie
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  border:
                  const Border(top: BorderSide(color: Colors.white12)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: "Ajouter un commentaire...",
                          hintStyle: TextStyle(color: Colors.white54),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    isUpdating
                        ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.cyanAccent),
                    )
                        : IconButton(
                      onPressed: () async {
                        final text = _commentController.text.trim();
                        if (text.isNotEmpty) {
                          setState(() => isUpdating = true);
                          await SocialService.addComment(
                              post.id, text);
                          _commentController.clear();
                          setState(() => isUpdating = false);
                        }
                      },
                      icon: const Icon(Icons.send,
                          color: Colors.cyanAccent),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
