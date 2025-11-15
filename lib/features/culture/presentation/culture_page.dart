import 'package:flutter/material.dart';

class CulturePage extends StatefulWidget {
  const CulturePage({super.key});

  @override
  State<CulturePage> createState() => _CulturePageState();
}

class _CulturePageState extends State<CulturePage> {
  int _index = 0;

  static final List<Map<String, dynamic>> _pagesData = [
    {'title': 'Articles culturels', 'color': Colors.deepPurpleAccent},
    {'title': 'Événements', 'color': Colors.orangeAccent},
    {'title': 'Galerie', 'color': Colors.tealAccent},
    {'title': 'Découvertes culturelles', 'color': Colors.pinkAccent},
    {'title': 'Artistes & Créateurs', 'color': Colors.blueAccent},
    {'title': 'Favoris', 'color': Colors.redAccent},
    {'title': 'Communauté', 'color': Colors.greenAccent},
  ];

  Widget _buildPage(Map<String, dynamic> page) {
    return Container(
      key: ValueKey(page['title']),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [page['color'].withOpacity(0.6), page['color'].withOpacity(0.3)],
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
              page['title'],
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
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Culture & Découvertes'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.shade400,
        elevation: 4,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: _buildPage(_pagesData[_index]),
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
          selectedItemColor: Colors.deepPurple,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: false,
          onTap: (i) => setState(() => _index = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.article), label: 'Articles'),
            BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Événements'),
            BottomNavigationBarItem(icon: Icon(Icons.photo_library), label: 'Galerie'),
            BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Découverte'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Artistes'),
            BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Favoris'),
            BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Communauté'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Action rapide pour ajouter un article ou une découverte
        },
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
