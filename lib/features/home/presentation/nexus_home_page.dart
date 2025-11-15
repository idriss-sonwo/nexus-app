import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../global/widgets/avatar_global.dart';
import '../../../core/theme/app_theme.dart';

class NexusHomePage extends StatefulWidget {
  const NexusHomePage({super.key});

  @override
  State<NexusHomePage> createState() => _NexusHomePageState();
}

class _NexusHomePageState extends State<NexusHomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late String _selectedQuote;

  final List<String> _welcomeQuotes = [
    "Explore ton univers, un monde à la fois 🌍",
    "Chaque thématique est une aventure. Prêt à commencer ? ✨",
    "Découvre, partage et grandis avec Nexus 🌱",
    "Crée ton monde, connecte-toi aux autres 💫",
    "Bienvenue dans ton espace d'inspiration et de rencontre 🌈",
  ];

  @override
  void initState() {
    super.initState();
    _selectedQuote = _welcomeQuotes[Random().nextInt(_welcomeQuotes.length)];

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themes = [
      {
        'title': 'Social',
        'icon': Icons.people,
        'route': '/social',
        'color': AppColors.primary
      },
      {
        'title': 'Culture',
        'icon': Icons.palette,
        'route': '/culture',
        'color': Colors.deepPurple
      },
      {
        'title': 'Bien-être',
        'icon': Icons.self_improvement,
        'route': '/bien-etre',
        'color': Colors.teal
      },
      {
        'title': 'Rencontres',
        'icon': Icons.favorite,
        'route': '/rencontre',
        'color': Colors.pinkAccent
      },
      {
        'title': 'Chat',
        'icon': Icons.chat_bubble,
        'route': '/chat',
        'color': Colors.orange
      },
      {
        'title': 'Découverte',
        'icon': Icons.explore,
        'route': '/explore',
        'color': Colors.blue
      },
      {
        'title': 'Vente',
        'icon': Icons.shop,
        'route': '/vente',
        'color': Colors.green
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nexus'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: AvatarGlobal(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "👋 Bonjour, Explorateur",
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _selectedQuote,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                itemCount: themes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemBuilder: (context, index) {
                  final theme = themes[index];
                  return GestureDetector(
                    onTap: () => context.push(theme['route'] as String),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        gradient: LinearGradient(
                          colors: [
                            (theme['color'] as Color).withOpacity(0.8),
                            (theme['color'] as Color).withOpacity(0.4),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (theme['color'] as Color).withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(4, 6),
                          )
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(theme['icon'] as IconData,
                              size: 48, color: Colors.black),
                          const SizedBox(height: 12),
                          Text(
                            theme['title'] as String,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
