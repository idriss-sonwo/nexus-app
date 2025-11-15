import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/social_user_model.dart';
import '../models/post_model.dart';

class SocialService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // ============================
  // 🔹 UTILISATEURS
  // ============================

  static Future<void> createUser(SocialUserModel user) async {
    final ref = _firestore.collection('users').doc(user.id);
    await ref.set(user.toMap(), SetOptions(merge: true));
  }

  static Future<SocialUserModel?> getUser(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (!doc.exists) return null;
    return SocialUserModel.fromMap(doc.data()!, doc.id);
  }

  static Future<List<SocialUserModel>> getAllUsers() async {
    final query = await _firestore.collection('users').get();
    return query.docs.map((doc) => SocialUserModel.fromMap(doc.data(), doc.id)).toList();
  }

  static Future<void> updateUser(SocialUserModel user) async {
    await _firestore.collection('users').doc(user.id).update(user.toMap());
  }

  // ============================
  // 🔹 STREAMS UTILISATEURS
  // ============================

  static Stream<List<SocialUserModel>> streamAllUsers() {
    return _firestore.collection('users').snapshots().map(
          (snap) => snap.docs.map((doc) => SocialUserModel.fromMap(doc.data(), doc.id)).toList(),
    );
  }

  static Stream<SocialUserModel> streamUser(String userId) {
    return _firestore.collection('users').doc(userId).snapshots().map(
          (doc) => SocialUserModel.fromMap(doc.data()!, doc.id),
    );
  }

  // ============================
  // 🔹 FOLLOW / UNFOLLOW
  // ============================

  static Future<void> toggleFollow(SocialUserModel currentUser, SocialUserModel targetUser) async {
    final currentRef = _firestore.collection('users').doc(currentUser.id);
    final targetRef = _firestore.collection('users').doc(targetUser.id);

    final isFollowing = currentUser.following.contains(targetUser.id);

    await currentRef.update({
      'following': isFollowing
          ? FieldValue.arrayRemove([targetUser.id])
          : FieldValue.arrayUnion([targetUser.id])
    });

    await targetRef.update({
      'followers': isFollowing
          ? FieldValue.arrayRemove([currentUser.id])
          : FieldValue.arrayUnion([currentUser.id])
    });
  }

  // ============================
  // 🔹 POSTS
  // ============================

  static const int maxFileSize = 10 * 1024 * 1024; // 10 Mo max
  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png', 'mp4'];

  static Future<String> _uploadMedia(File file, String path) async {
    final ext = file.path.split('.').last.toLowerCase();
    if (!allowedExtensions.contains(ext)) throw Exception("Type de fichier non autorisé : $ext");

    final fileSize = await file.length();
    if (fileSize > maxFileSize) throw Exception("Fichier trop volumineux (${fileSize / 1024 / 1024} Mo > 10 Mo)");

    final ref = _storage.ref().child(path);
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  static Future<void> addPost({
    required SocialUserModel author,
    required String content,
    File? mediaFile,
    required PostType type,
  }) async {
    try {
      final postId = _firestore.collection('posts').doc().id;
      String? mediaUrl;
      if (mediaFile != null) {
        final ext = mediaFile.path.split('.').last;
        final storagePath = 'posts/$postId/${DateTime.now().millisecondsSinceEpoch}.$ext';
        mediaUrl = await _uploadMedia(mediaFile, storagePath);
      }

      final post = PostModel(
        id: postId,
        author: author,
        content: content,
        likes: 0,
        comments: [],
        isLiked: false,
        createdAt: DateTime.now(),
        type: type,
        mediaUrl: mediaUrl,
      );

      await _firestore.collection('posts').doc(postId).set(post.toMap());
    } catch (e) {
      throw Exception("Erreur lors de la création du post : $e");
    }
  }

  static Future<List<PostModel>> getAllPosts() async {
    final query = await _firestore.collection('posts').orderBy('createdAt', descending: true).get();
    return query.docs.map((doc) => PostModel.fromMap(doc.data(), doc.id)).toList();
  }

  static Future<List<PostModel>> getUserPosts(String userId) async {
    final query = await _firestore.collection('posts').where('authorId', isEqualTo: userId).orderBy('createdAt', descending: true).get();
    return query.docs.map((doc) => PostModel.fromMap(doc.data(), doc.id)).toList();
  }

  static Stream<List<PostModel>> streamUserPosts(String userId) {
    return _firestore
        .collection('posts')
        .where('authorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => PostModel.fromMap(doc.data(), doc.id)).toList());
  }

  static Future<void> updatePost(PostModel post) async {
    await _firestore.collection('posts').doc(post.id).update(post.toMap());
  }

  static Future<void> deletePost(String postId) async {
    await _firestore.collection('posts').doc(postId).delete();
  }

  static Future<void> toggleLike(PostModel post, bool isLiked) async {
    await _firestore.collection('posts').doc(post.id).update({
      'likes': FieldValue.increment(isLiked ? 1 : -1),
      'isLiked': isLiked,
    });
  }

  static Future<void> addComment(String postId, String text) async {
    await _firestore.collection('posts').doc(postId).update({
      'comments': FieldValue.arrayUnion([text]),
    });
  }

  static Stream<PostModel> streamPost(String postId) {
    return _firestore.collection('posts').doc(postId).snapshots().map(
          (doc) {
        if (!doc.exists) throw Exception("Post non trouvé");
        return PostModel.fromMap(doc.data()!, doc.id);
      },
    );
  }
}
