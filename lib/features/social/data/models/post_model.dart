import 'package:cloud_firestore/cloud_firestore.dart';
import 'social_user_model.dart';

enum PostType { text, image, video, status }

class PostModel {
  final String id;
  final SocialUserModel author;
  final String content;
  final int likes;
  final List<String> comments;
  final bool isLiked;
  final DateTime createdAt;
  final PostType type;
  final String? mediaUrl;

  PostModel({
    required this.id,
    required this.author,
    required this.content,
    this.likes = 0,
    this.comments = const [],
    this.isLiked = false,
    required this.createdAt,
    this.type = PostType.text,
    this.mediaUrl,
  });

  factory PostModel.fromMap(Map<String, dynamic> data, String documentId) {
    PostType parseType(String? s) {
      switch (s) {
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

    return PostModel(
      id: documentId,
      author: SocialUserModel(
        id: data['authorId'] ?? '',
        name: data['authorName'] ?? 'Anonyme',
        avatarUrl: data['authorAvatar'] ?? '',
      ),
      content: data['content'] ?? '',
      likes: data['likes'] ?? 0,
      comments: data['comments'] != null ? List<String>.from(data['comments']) : [],
      isLiked: data['isLiked'] ?? false,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      type: parseType(data['type']),
      mediaUrl: data['mediaUrl'],
    );
  }

  Map<String, dynamic> toMap() => {
    'authorId': author.id,
    'authorName': author.name,
    'authorAvatar': author.avatarUrl,
    'content': content,
    'likes': likes,
    'comments': comments,
    'isLiked': isLiked,
    'createdAt': createdAt,
    'type': type.toString().split('.').last,
    'mediaUrl': mediaUrl,
  };

  PostModel copyWith({
    int? likes,
    List<String>? comments,
    bool? isLiked,
  }) =>
      PostModel(
        id: id,
        author: author,
        content: content,
        likes: likes ?? this.likes,
        comments: comments ?? this.comments,
        isLiked: isLiked ?? this.isLiked,
        createdAt: createdAt,
        type: type,
        mediaUrl: mediaUrl,
      );
}
