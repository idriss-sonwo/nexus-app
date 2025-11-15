import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'core/firebase/firebase_config.dart';
import 'routes/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseConfig.initFirebase();
  runApp(const NexusApp());
}

class NexusApp extends StatelessWidget {
  const NexusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final isLoggedIn = snapshot.hasData;

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            home: Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        // 🔥 Redirige dynamiquement selon état
        if (!isLoggedIn) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            AppRouter.router.go('/login');
          });
        }

        return MaterialApp.router(
          title: 'Nexus',
          debugShowCheckedModeBanner: false,
          routerConfig: AppRouter.router, // ✅ une seule ligne suffit
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.blueAccent,
          ),
        );
      },
    );
  }
}
