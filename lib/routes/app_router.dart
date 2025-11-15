import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Pages principales
import 'package:nexus/features/home/presentation/nexus_home_page.dart';
import 'package:nexus/features/bien_etre/presentation/bien_etre_page.dart';
import 'package:nexus/features/chat/presentation/chat_page.dart';
import 'package:nexus/features/culture/presentation/culture_page.dart';
import 'package:nexus/features/explore/presentation/explore_page.dart';
import 'package:nexus/features/rencontre/presentation/rencontre_page.dart';
import 'package:nexus/features/social/presentation/pages/social_home_page.dart';

import 'package:nexus/features/vente/presentation/vente_page.dart';

// Pages d’authentification
import 'package:nexus/features/auth/presentation/login_page.dart';
import 'package:nexus/features/auth/presentation/register_page.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/login', // redirigé vers login par défaut
    routes: [
      // 🔐 Authentification
      GoRoute(
        path: '/login',
        name: 'login',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const LoginPage(),
        ),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const RegisterPage(),
        ),
      ),

      // 🏠 Accueil
      GoRoute(
        path: '/',
        name: 'home',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const NexusHomePage(),
        ),
      ),

      // 💬 Social
      GoRoute(
        path: '/social',
        name: 'social',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const SocialHomePage(),
        ),
      ),

      // 🎭 Culture
      GoRoute(
        path: '/culture',
        name: 'culture',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const CulturePage(),
        ),
      ),

      // 🌱 Bien-être
      GoRoute(
        path: '/bien-etre',
        name: 'bienEtre',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const BienEtrePage(),
        ),
      ),

      // 💌 Chat
      GoRoute(
        path: '/chat',
        name: 'chat',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const ChatPage(),
        ),
      ),

      // ❤️ Rencontres
      GoRoute(
        path: '/rencontre',
        name: 'rencontre',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const RencontrePage(),
        ),
      ),

      // 🌐 Découverte
      GoRoute(
        path: '/explore',
        name: 'explore',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const ExplorePage(),
        ),
      ),

      // 🛍️ Vente
      GoRoute(
        path: '/vente',
        name: 'vente',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const VentePage(),
        ),
      ),
    ],
  );

  /// 🔄 Animation uniforme (fade transition)
  static CustomTransitionPage<void> _buildTransitionPage({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          ),
          child: child,
        );
      },
    );
  }
}
