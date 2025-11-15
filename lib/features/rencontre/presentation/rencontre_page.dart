import 'package:flutter/material.dart';

class RencontrePage extends StatefulWidget {
  const RencontrePage({super.key});

  @override
  State<RencontrePage> createState() => _RencontrePageState();
}

class _RencontrePageState extends State<RencontrePage> {
  int _index = 0;

  static final List<Widget> _pages = [
    _buildPage('Suggestions', Colors.pinkAccent),
    _buildPage('Discussions', Colors.deepPurpleAccent),
    _buildPage('Profil', Colors.orangeAccent),
    _buildPage('Activité', Colors.tealAccent),
    _buildPage('Filtres', Colors.lightBlueAccent),
  ];

  static Widget _buildPage(String title, Color color) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.6), color.withOpacity(0.3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Card(
          elevation: 12,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          margin: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Text(
              title,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Rencontres Modernes'),
        centerTitle: true,
        backgroundColor: Colors.pink.shade400,
        elevation: 4,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: _pages[_index],
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 4),
            )
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          currentIndex: _index,
          selectedItemColor: Colors.pink,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: false,
          onTap: (i) => setState(() => _index = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Suggestions'),
            BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Discussions'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
            BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Activité'),
            BottomNavigationBarItem(icon: Icon(Icons.filter_alt), label: 'Filtres'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Action pour "Nouvelle rencontre" ou "Swipe"
        },
        backgroundColor: Colors.pink,
        child: const Icon(Icons.flash_on),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
