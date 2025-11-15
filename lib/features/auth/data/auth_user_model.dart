// lib/features/auth/data/models/auth_user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthUserModel {
  final String uid;
  final String? name;
  final String? email;
  final String? photoUrl;
  final String? fcmToken;
  final DateTime createdAt;

  AuthUserModel({
    required this.uid,
    this.name,
    this.email,
    this.photoUrl,
    this.fcmToken,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'fcmToken': fcmToken,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory AuthUserModel.fromMap(Map<String, dynamic> map) {
    return AuthUserModel(
      uid: map['uid'] ?? '',
      name: map['name'],
      email: map['email'],
      photoUrl: map['photoUrl'],
      fcmToken: map['fcmToken'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}
