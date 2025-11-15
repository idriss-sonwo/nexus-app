import 'package:flutter/material.dart';

class BienEtrePage extends StatefulWidget {
  const BienEtrePage({super.key});

  @override
  State<BienEtrePage> createState() => _BienEtrePageState();
}

class _BienEtrePageState extends State<BienEtrePage> with SingleTickerProviderStateMixin {
  int _index = 0;

  static final _pages = [
    _buildPage('Conseils santé', Colors.redAccent),
    _buildPage('Méditation & Relaxation', Colors.deepPurpleAccent),
    _buildPage('Nutrition & Recettes', Colors.orangeAccent),
    _buildPage('Fitness & Exercices', Colors.greenAccent),
    _buildPage('Sommeil & Repos', Colors.blueAccent),
    _buildPage('Statistiques & Progrès', Colors.purpleAccent),
    _buildPage('Motivation & Défis', Colors.tealAccent),
  ];

  static Widget _buildPage(String title, Color color) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.7), color.withOpacity(0.3)],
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
        title: const Text('Bien-être & Lifestyle'),
        centerTitle: true,
        backgroundColor: Colors.teal.shade400,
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
          selectedItemColor: Colors.teal,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: false,
          onTap: (i) => setState(() => _index = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Santé'),
            BottomNavigationBarItem(icon: Icon(Icons.self_improvement), label: 'Méditation'),
            BottomNavigationBarItem(icon: Icon(Icons.restaurant), label: 'Nutrition'),
            BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Fitness'),
            BottomNavigationBarItem(icon: Icon(Icons.bedtime), label: 'Sommeil'),
            BottomNavigationBarItem(icon: Icon(Icons.insert_chart), label: 'Stats'),
            BottomNavigationBarItem(icon: Icon(Icons.lightbulb_outline), label: 'Motivation'),
          ],
        ),
      ),
    );
  }
}
