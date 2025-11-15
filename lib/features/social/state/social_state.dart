import 'dart:io';
import 'package:flutter/foundation.dart';
import '../data/models/post_model.dart';
import '../data/models/social_user_model.dart';
import '../data/services/social_service.dart';

class SocialState extends ChangeNotifier {
  List<SocialUserModel> users = [];
  List<PostModel> posts = [];
  bool isLoading = false;

  SocialState() {
    init();
  }

  // 🔹 Initialisation : en temps réel avec Firestore
  Future<void> init() async {
    isLoading = true;
    notifyListeners();

    // 🔹 Stream des utilisateurs
    SocialService.streamAllUsers().listen((list) {
      users = list;
      notifyListeners();
    });

    // 🔹 Stream des posts
    //SocialService.streamAllPosts().listen((list) {
      //posts = list;
     // notifyListeners();
    //});

    isLoading = false;
    notifyListeners();
  }

  // 🔹 Ajouter un post
  Future<void> addPost({
    required SocialUserModel author,
    required String content,
    File? mediaFile,
    required PostType type,
  }) async {
    try {
      await SocialService.addPost(
        author: author,
        content: content,
        mediaFile: mediaFile,
        type: type,
      );
    } catch (e) {
      debugPrint("Erreur ajout post: $e");
    }
  }

  // 🔹 Like / Unlike
  Future<void> toggleLike(PostModel post) async {
    try {
      final index = posts.indexWhere((p) => p.id == post.id);
      if (index == -1) return;

      final isLikedNow = !post.isLiked;

      posts[index] = post.copyWith(
        isLiked: isLikedNow,
        likes: isLikedNow ? post.likes + 1 : post.likes - 1,
      );
      notifyListeners();

      await SocialService.toggleLike(post, isLikedNow);
    } catch (e) {
      debugPrint("Erreur toggle like: $e");
    }
  }

  // 🔹 Ajouter un commentaire
  Future<void> addComment(String postId, String text) async {
    try {
      final index = posts.indexWhere((p) => p.id == postId);
      if (index == -1) return;

      final post = posts[index];

      posts[index] = post.copyWith(
        comments: [...post.comments, text],
      );
      notifyListeners();

      await SocialService.addComment(postId, text);
    } catch (e) {
      debugPrint("Erreur add comment: $e");
    }
  }

  // 🔹 Suivre / Ne plus suivre (100% Firestore)
  Future<void> toggleFollow(SocialUserModel currentUser, SocialUserModel targetUser) async {
    try {
      await SocialService.toggleFollow(currentUser, targetUser);
    } catch (e) {
      debugPrint("Erreur toggle follow: $e");
    }
  }

  // 🔹 Stream d’un post en temps réel
  Stream<PostModel> streamPost(String postId) {
    return SocialService.streamPost(postId);
  }
}
