import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AvatarGlobal extends StatelessWidget {
  const AvatarGlobal({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final photoUrl = user?.photoURL;
    final name = user?.displayName ?? 'Explorateur';

    return GestureDetector(
      onTap: () {
        // plus tard : ouvrir les paramètres globaux
      },
      child: CircleAvatar(
        radius: 22,
        backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
        backgroundColor: Colors.grey[300],
        child: photoUrl == null
            ? Text(
          name[0].toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        )
            : null,
      ),
    );
  }
}
