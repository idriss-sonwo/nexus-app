// lib/features/social/presentation/pages/social_notifications_page.dart
import 'package:flutter/material.dart';

class SocialNotificationsPage extends StatelessWidget {
  const SocialNotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      {'user': 'Amina', 'message': 'a aimé votre post 💖'},
      {'user': 'Lucas', 'message': 'a commenté : "Super idée !" 💬'},
      {'user': 'Khadija', 'message': 'vous a suivi 🔔'},
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final notif = notifications[index];
        return Card(
          color: Colors.white.withOpacity(0.08),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.cyanAccent,
              child: Icon(Icons.person, color: Colors.black),
            ),
            title: Text(notif['user']!,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text(notif['message']!,
                style: const TextStyle(color: Colors.white70)),
          ),
        );
      },
    );
  }
}
