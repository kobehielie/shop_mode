import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final supabase = Supabase.instance.client;
  double _revenus = 0;
  int _nbCommandes = 0;
  int _nbProduits = 0;
  int _commandesLivrees = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _chargerStats();
  }

  Future<void> _chargerStats() async {
    try {
      final commandes = await supabase.from('commandes').select('total, statut');
      final produits = await supabase.from('produits').select('id');
      double total = 0;
      int livrees = 0;
      for (var c in commandes) {
        total += (c['total'] as num).toDouble();
        if (c['statut'] == 'livree') livrees++;
      }
      setState(() {
        _revenus = total;
        _nbCommandes = (commandes as List).length;
        _nbProduits = (produits as List).length;
        _commandesLivrees = livrees;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Statistiques',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF6C63FF),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _statGrande('Revenus totaux',
                      '${_revenus.toStringAsFixed(0)} FCFA',
                      Icons.payments, const Color(0xFF6C63FF)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _statPetite('Commandes',
                          '$_nbCommandes', Icons.receipt_long, Colors.orange)),
                      const SizedBox(width: 12),
                      Expanded(child: _statPetite('Livrées',
                          '$_commandesLivrees', Icons.check_circle, Colors.green)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _statPetite('Produits',
                          '$_nbProduits', Icons.inventory_2, Colors.blue)),
                      const SizedBox(width: 12),
                      Expanded(child: _statPetite('Panier moyen',
                          _nbCommandes > 0
                              ? '${(_revenus / _nbCommandes).toStringAsFixed(0)} F'
                              : '0 F',
                          Icons.shopping_cart, Colors.purple)),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _statGrande(String label, String valeur, IconData icon, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 40),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
              Text(valeur,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statPetite(String label, String valeur, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(valeur,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label,
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}