import 'package:flutter/material.dart';
import '../models/produit.dart';
import 'commande_screen.dart';

class PanierScreen extends StatelessWidget {
  final List<Map<String, dynamic>> panier;
  final VoidCallback onPanierVide;

  const PanierScreen({super.key, required this.panier, required this.onPanierVide});

  @override
  Widget build(BuildContext context) {
    final total = panier.fold<double>(0, (sum, item) => sum + (item['produit'] as Produit).prix * item['quantite']);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Panier', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF6C63FF),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: panier.isEmpty
          ? const Center(child: Text('🛒 Votre panier est vide', style: TextStyle(fontSize: 18, color: Colors.grey)))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: panier.length,
                    itemBuilder: (context, index) {
                      final item = panier[index];
                      final produit = item['produit'] as Produit;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const Icon(Icons.checkroom, color: Color(0xFF6C63FF)),
                          title: Text(produit.nom),
                          subtitle: Text('Taille: ${item['taille']} • Qté: ${item['quantite']}'),
                          trailing: Text(
                            '${(produit.prix * item['quantite']).toStringAsFixed(0)} FCFA',
                            style: const TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, -2))],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total :', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text('${total.toStringAsFixed(0)} FCFA', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF6C63FF))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CommandeScreen(
                                  panier: panier,
                                  onCommandeReussie: () {
                                    onPanierVide();
                                    Navigator.popUntil(context, (route) => route.isFirst);
                                  },
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C63FF),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Commander', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}