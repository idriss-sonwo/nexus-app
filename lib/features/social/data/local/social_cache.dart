// lib/features/social/data/local/social_cache.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post_model.dart';
import '../models/social_user_model.dart';

class SocialCache {
  static const _postsKey = 'cached_posts';
  static const _usersKey = 'cached_users';

  // -----------------------
  // POSTS
  // -----------------------

  /// Sauvegarde les posts en cache local
  static Future<void> savePosts(List<PostModel> posts) async {
    final prefs = await SharedPreferences.getInstance();

    final encoded = jsonEncode(
      posts.map((p) => {
        'id': p.id,
        'authorId': p.author.id,
        'authorName': p.author.name,
        'authorAvatar': p.author.avatarUrl,
        'content': p.content,
        'likes': p.likes,
        'comments': p.comments,
        'isLiked': p.isLiked,
        'createdAt': p.createdAt.toIso8601String(),
        'type': p.type.toString().split('.').last,
        'mediaUrl': p.mediaUrl,
      }).toList(),
    );

    await prefs.setString(_postsKey, encoded);
  }

  /// Récupère les posts depuis le cache local
  static Future<List<PostModel>> loadPosts() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_postsKey);

    if (jsonString == null) return [];

    final List decoded = jsonDecode(jsonString);

    return decoded.map((data) {
      return PostModel(
        id: data['id'],
        author: SocialUserModel(
          id: data['authorId'],
          name: data['authorName'],
          avatarUrl: data['authorAvatar'],
        ),
        content: data['content'],
        likes: data['likes'],
        comments: List<String>.from(data['comments']),
        isLiked: data['isLiked'] ?? false,
        createdAt: DateTime.tryParse(data['createdAt']) ?? DateTime.now(),
        type: _parseType(data['type']),
        mediaUrl: data['mediaUrl'],
      );
    }).toList();
  }

  static PostType _parseType(String? type) {
    switch (type) {
      case 'image':
        return PostType.image;
      case 'video':
        return PostType.video;
      case 'status':
        return PostType.status;
      default:
        return PostType.text;
    }
  }

  // -----------------------
  // USERS
  // -----------------------

  static Future<void> saveUsers(List<SocialUserModel> users) async {
    final prefs = await SharedPreferences.getInstance();

    final encoded = jsonEncode(
      users.map((u) => {
        'id': u.id,
        'name': u.name,
        'avatarUrl': u.avatarUrl,
        'isFollowing': u.isFollowing,
      }).toList(),
    );

    await prefs.setString(_usersKey, encoded);
  }

  static Future<List<SocialUserModel>> loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_usersKey);

    if (jsonString == null) return [];

    final List decoded = jsonDecode(jsonString);

    return decoded.map((data) {
      return SocialUserModel(
        id: data['id'],
        name: data['name'],
        avatarUrl: data['avatarUrl'],
        following: data['isFollowing'] ?? false,
      );
    }).toList();
  }

  // -----------------------
  // CLEAR CACHE
  // -----------------------

  static Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_postsKey);
    await prefs.remove(_usersKey);
  }
}
