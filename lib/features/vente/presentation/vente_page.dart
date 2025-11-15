import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class VentePage extends StatefulWidget {
  const VentePage({super.key});

  @override
  State<VentePage> createState() => _VentePageState();
}

class _VentePageState extends State<VentePage> {
  int _index = 0;

  final List<Widget> _pages = [];

  @override
  void initState() {
    super.initState();
    _pages.add(_buildProductsPage());
    _pages.add(const Center(child: Text('Catégories', style: TextStyle(fontSize: 24))));
    _pages.add(const Center(child: Text('Panier', style: TextStyle(fontSize: 24))));
    _pages.add(const Center(child: Text('Commandes', style: TextStyle(fontSize: 24))));
    _pages.add(const Center(child: Text('Profil', style: TextStyle(fontSize: 24))));
  }

  Widget _buildProductsPage() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Nos produits en vente',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2),
          const SizedBox(height: 16),
          // Grid des produits
          Expanded(
            child: GridView.builder(
              itemCount: 6, // exemple
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              itemBuilder: (context, index) {
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                            color: Colors.grey.shade300,
                          ),
                          child: const Center(
                            child: Icon(Icons.shopping_bag, size: 48, color: Colors.white),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Produit ${index + 1}',
                          style: const TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms, delay: (index * 100).ms).slideX(begin: 0.2);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _index = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          _index == 0
              ? 'Boutique'
              : _index == 1
              ? 'Catégories'
              : _index == 2
              ? 'Panier'
              : _index == 3
              ? 'Commandes'
              : 'Profil',
        ),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: _pages[_index]),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Produits'),
          BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Catégories'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Panier'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Commandes'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
