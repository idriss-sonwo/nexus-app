class SocialUserModel {
  final String id;
  final String name;
  final String avatarUrl;
  final List<String> followers; // UID des abonnés
  final List<String> following; // UID des personnes suivies

  SocialUserModel({
    required this.id,
    required this.name,
    required this.avatarUrl,
    this.followers = const [],
    this.following = const [],
  });

  /// Vérifie si l'utilisateur courant suit un autre utilisateur
  bool isFollowing(String userId) => following.contains(userId);

  factory SocialUserModel.fromMap(Map<String, dynamic> data, [String? documentId]) {
    return SocialUserModel(
      id: documentId ?? data['id'] ?? '',
      name: data['name'] ?? 'Utilisateur',
      avatarUrl: data['avatarUrl'] ?? '',
      followers: List<String>.from(data['followers'] ?? []),
      following: List<String>.from(data['following'] ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'avatarUrl': avatarUrl,
    'followers': followers,
    'following': following,
  };

  SocialUserModel copyWith({
    String? name,
    String? avatarUrl,
    List<String>? followers,
    List<String>? following,
  }) {
    return SocialUserModel(
      id: id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      followers: followers ?? this.followers,
      following: following ?? this.following,
    );
  }
}
