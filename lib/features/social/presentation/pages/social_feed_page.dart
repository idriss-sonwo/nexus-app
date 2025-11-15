// lib/features/social/presentation/pages/social_feed_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:nexus/core/theme/app_theme.dart';
import 'package:nexus/global/widgets/avatar_global.dart';
import 'package:nexus/features/social/data/models/post_model.dart';
import 'package:nexus/features/social/data/models/social_user_model.dart';
import 'package:nexus/features/social/data/services/social_service.dart';
import 'package:nexus/features/social/presentation/pages/post_detail_page.dart';
import 'package:nexus/features/social/presentation/pages/social_profile_page.dart';
import 'package:nexus/features/social/presentation/pages/social_create_post_page.dart';

/// SocialFeedPage — modernisé / futuriste (mix A + C)
class SocialFeedPage extends StatefulWidget {
  final SocialUserModel currentUser;
  const SocialFeedPage({super.key, required this.currentUser});

  @override
  State<SocialFeedPage> createState() => _SocialFeedPageState();
}

class _SocialFeedPageState extends State<SocialFeedPage> with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  List<PostModel> posts = [];
  bool isLoading = true;
  bool showScrollTop = false;

  // Small controller used for the heart (double-tap) animation
  late final AnimationController _heartController;

  @override
  void initState() {
    super.initState();
    _heartController = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _scrollController.addListener(_onScroll);
    _loadPosts();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _heartController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.offset > 400 && !showScrollTop) {
      setState(() => showScrollTop = true);
    } else if (_scrollController.offset <= 400 && showScrollTop) {
      setState(() => showScrollTop = false);
    }
  }

  Future<void> _loadPosts() async {
    setState(() => isLoading = true);
    try {
      final fetched = await SocialService.getAllPosts();
      // ensure type matches PostModel list
      setState(() {
        posts = fetched;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Erreur chargement posts: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> _toggleLike(PostModel post) async {
    final index = posts.indexWhere((p) => p.id == post.id);
    if (index == -1) return;

    final updated = post.copyWith(
      isLiked: !post.isLiked,
      likes: post.isLiked ? post.likes - 1 : post.likes + 1,
    );

    setState(() => posts[index] = updated);

    try {
      await SocialService.toggleLike(post, updated.isLiked);
    } catch (e) {
      debugPrint('Erreur toggleLike: $e');
    }
  }

  void _openProfile(SocialUserModel user) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => SocialProfilePage(user: user)));
  }

  void _openPostDetail(PostModel post) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PostDetailPage(post: post)));
  }

  void _openCreatePost() {
    Navigator.of(context)
        .push(MaterialPageRoute(
      builder: (_) => SocialCreatePostPage(currentUser: widget.currentUser),
    ))
        .then((_) => _loadPosts());
  }


  // Scroll-to-top helper
  void _scrollToTop() {
    _scrollController.animateTo(0, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
  }

  // visual like flash when double tapping
  Future<void> _performDoubleTapLike(PostModel post, int index) async {
    // locally update immediately
    final updated = post.copyWith(isLiked: true, likes: post.isLiked ? post.likes : post.likes + 1);
    setState(() => posts[index] = updated);
    _heartController.forward(from: 0);
    try {
      await SocialService.toggleLike(post, true);
    } catch (e) {
      debugPrint("Erreur double-tap like: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06060A),
      appBar: AppBar(
        title: const Text('Fil d’actualité'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: const [Padding(padding: EdgeInsets.only(right: 16), child: AvatarGlobal())],
      ),
      // no FAB (create is in SocialHomePage bottom nav) — we keep an action below
      floatingActionButton: showScrollTop
          ? FloatingActionButton(
        onPressed: _scrollToTop,
        backgroundColor: Colors.cyanAccent,
        child: const Icon(Icons.arrow_upward, color: Colors.black),
      )
          : null,
      body: RefreshIndicator(
        onRefresh: _loadPosts,
        color: Colors.cyanAccent,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // Sliver padding + status bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _buildTopArea(),
              ),
            ),

            // Status / Stories carousel
            if (posts.any((p) => p.type == PostType.status))
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 12),
                  child: _buildStatusBar(posts.where((p) => p.type == PostType.status).toList()),
                ),
              ),

            // "Pour vous" banner (small)
            SliverToBoxAdapter(
              child: _buildForYouBanner(),
            ),

            // Posts list
            SliverList(
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  final post = posts[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: _buildPostCard(post: post, index: index),
                  );
                },
                childCount: posts.length,
              ),
            ),

            // bottom padding
            SliverToBoxAdapter(child: const SizedBox(height: 60)),
          ],
        ),
      ),
    );
  }

  Widget _buildTopArea() {
    return Row(
      children: [
        // quick "create status" card
        Expanded(
          child: GestureDetector(
            onTap: _openCreatePost,
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.white.withOpacity(0.05), Colors.white.withOpacity(0.02)]),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.04)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: widget.currentUser.avatarUrl.isNotEmpty ? NetworkImage(widget.currentUser.avatarUrl) : null,
                    child: widget.currentUser.avatarUrl.isEmpty ? const Icon(Icons.person, color: Colors.white70) : null,
                  ),
                  const SizedBox(width: 12),
                  Text('Que veux-tu partager ?', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white54)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Quick shortcuts
        Container(
          height: 60,
          width: 60,
          decoration: BoxDecoration(color: Colors.cyanAccent, borderRadius: BorderRadius.circular(12)),
          child: IconButton(
            onPressed: _openCreatePost,
            icon: const Icon(Icons.add, color: Colors.black),
          ),
        )
      ],
    );
  }

  Widget _buildForYouBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.cyanAccent.withOpacity(0.2), Colors.purpleAccent.withOpacity(0.08)]),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            const Icon(Icons.star, color: Colors.cyanAccent),
            const SizedBox(width: 10),
            Expanded(child: Text('Pour vous — recommandations basées sur vos interactions', style: TextStyle(color: Colors.white70))),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () {},
              child: const Text('Découvrir', style: TextStyle(color: Colors.cyanAccent)),
            )
          ],
        ),
      ),
    ).animate().fadeIn(duration: 450.ms).slideY(begin: 0.02);
  }

  Widget _buildStatusBar(List<PostModel> statuses) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        scrollDirection: Axis.horizontal,
        itemCount: statuses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, idx) {
          final s = statuses[idx];
          return GestureDetector(
            onTap: () => _openPostDetail(s),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [Colors.white.withOpacity(0.03), Colors.white.withOpacity(0.02)]),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.cyanAccent.withOpacity(0.6), width: 2),
                    boxShadow: [BoxShadow(color: Colors.cyanAccent.withOpacity(0.03), blurRadius: 8)],
                    image: s.mediaUrl != null
                        ? DecorationImage(
                        image: s.mediaUrl!.startsWith('http') ? NetworkImage(s.mediaUrl!) : FileImage(File(s.mediaUrl!)) as ImageProvider,
                        fit: BoxFit.cover)
                        : null,
                  ),
                  child: s.mediaUrl == null
                      ? Center(child: Text(s.author.name.substring(0, 1).toUpperCase(), style: const TextStyle(color: Colors.white)))
                      : null,
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: 78,
                  child: Text(
                    s.author.name,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                )
              ],
            ),
          ).animate()
              .fadeIn(duration: 300.ms, delay: (idx * 40).ms)
              .scale(
            begin: const Offset(0.92, 0.92),
            end: const Offset(1, 1),
            duration: 350.ms,
            delay: (idx * 40).ms,
          );

        },
      ),
    );
  }

  Widget _buildPostCard({required PostModel post, required int index}) {
    // small computed offset for a very light parallax impression (visual only)
    final double parallaxOffset = ((_scrollController.hasClients ? _scrollController.offset : 0) / 1000) * ((index % 3) - 1);

    return GestureDetector(
      onDoubleTap: () => _performDoubleTapLike(post, index),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.04)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            InkWell(
              onTap: () => _openProfile(post.author),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(
                  children: [
                    CircleAvatar(radius: 22, backgroundImage: post.author.avatarUrl.isNotEmpty ? NetworkImage(post.author.avatarUrl) : null, child: post.author.avatarUrl.isEmpty ? const Icon(Icons.person, color: Colors.white70) : null),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(post.author.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(
                            _formatPostTime(post.createdAt),
                            style: const TextStyle(color: Colors.white54, fontSize: 12),
                          )
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {/* more actions */},
                      icon: const Icon(Icons.more_horiz, color: Colors.white54),
                    )
                  ],
                ),
              ),
            ),
            // Content text
            if (post.content.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(post.content, style: const TextStyle(color: Colors.white70)),
              ),
            if (post.content.isNotEmpty) const SizedBox(height: 12),

            // Media (image / video placeholder)
            if (post.mediaUrl != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Transform.translate(
                  offset: Offset(parallaxOffset * 30, 0), // subtle parallax
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: post.mediaUrl!.startsWith('http')
                        ? Image.network(post.mediaUrl!, fit: BoxFit.cover, height: 220, width: double.infinity)
                        : Image.file(File(post.mediaUrl!), fit: BoxFit.cover, height: 220, width: double.infinity),
                  ),
                ),
              ),

            // Actions row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => _toggleLike(post),
                    iconSize: 26,
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                      child: Icon(
                        post.isLiked ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(post.isLiked),
                        color: post.isLiked ? Colors.pinkAccent : Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('${post.likes}', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(width: 14),

                  // Quick reactions sample
                  GestureDetector(
                    onTap: () => _showReactions(post),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.02), borderRadius: BorderRadius.circular(20)),
                      child: Row(children: const [
                        Icon(Icons.emoji_emotions_outlined, color: Colors.white70, size: 18),
                        SizedBox(width: 6),
                        Text('Réagir', style: TextStyle(color: Colors.white70)),
                      ]),
                    ),
                  ),

                  const Spacer(),
                  IconButton(onPressed: () => _openPostDetail(post), icon: const Icon(Icons.chat_bubble_outline, color: Colors.white70)),
                  IconButton(onPressed: () {}, icon: const Icon(Icons.share_outlined, color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 450.ms, delay: (index * 40).ms)
        .slideY(begin: 0.02, duration: 400.ms);
  }

  String _formatPostTime(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'À l’instant';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    return '${diff.inDays}j';
  }

  // small reactions pop-up (basic)
  void _showReactions(PostModel post) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black87,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _reactionButton('❤️', 'Love', () => _applyReaction(post, 'love')),
              _reactionButton('😂', 'Haha', () => _applyReaction(post, 'haha')),
              _reactionButton('😮', 'Wow', () => _applyReaction(post, 'wow')),
              _reactionButton('😢', 'Sad', () => _applyReaction(post, 'sad')),
              _reactionButton('😡', 'Angry', () => _applyReaction(post, 'angry')),
            ],
          ),
        );
      },
    );
  }

  Widget _reactionButton(String emoji, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  void _applyReaction(PostModel post, String reaction) {
    // For now we simply show a snackbar and optionally send to backend later
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Réaction $reaction ajoutée')));
    // TODO: send reaction to SocialService (e.g. SocialService.addReaction(post.id, reaction))
  }
}
