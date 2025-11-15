import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


class SocialHomePage extends StatefulWidget {
  const SocialHomePage({super.key});

  @override
  State<SocialHomePage> createState() => _SocialHomePageState();
}

class _SocialHomePageState extends State<SocialHomePage> {
  int _selectedIndex = 0;

  // Liste des pages (contenu de chaque onglet)
  static final List<Widget> _pages = <Widget>[
    Center(
      child: Text('Fil d’actualité', style: TextStyle(fontSize: 24, color: Colors.white)),
    ),
    Center(
      child: Text('Explorer', style: TextStyle(fontSize: 24, color: Colors.white)),
    ),
    Center(
      child: Text('Créer un post', style: TextStyle(fontSize: 24, color: Colors.white)),
    ),
    Center(
      child: Text('Notifications', style: TextStyle(fontSize: 24, color: Colors.white)),
    ),
    Center(
      child: Text('Profil', style: TextStyle(fontSize: 24, color: Colors.white)),
    ),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Nexus',
          style: GoogleFonts.orbitron(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.blueAccent.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            currentIndex: _selectedIndex,
            selectedItemColor: Colors.cyanAccent,
            unselectedItemColor: Colors.white54,
            showUnselectedLabels: false,
            onTap: _onItemTapped,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home_rounded),
                label: 'Accueil',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.explore_outlined),
                activeIcon: Icon(Icons.explore_rounded),
                label: 'Explorer',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.add_circle_outline, size: 34),
                activeIcon: Icon(Icons.add_circle, size: 36),
                label: 'Créer',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite_border),
                activeIcon: Icon(Icons.favorite, color: Colors.pinkAccent),
                label: 'Notifs',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
