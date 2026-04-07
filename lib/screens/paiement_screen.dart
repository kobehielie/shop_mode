import 'package:flutter/material.dart';

class PaiementScreen extends StatefulWidget {
  final double montant;
  final String description;
  final VoidCallback onSuccess;

  const PaiementScreen({
    super.key,
    required this.montant,
    required this.description,
    required this.onSuccess,
  });

  @override
  State<PaiementScreen> createState() => _PaiementScreenState();
}

class _PaiementScreenState extends State<PaiementScreen> {
  void _simulerPaiement(String moyen) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 70),
            const SizedBox(height: 16),
            const Text(
              'Paiement réussi ! 🎉',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.montant.toStringAsFixed(0)} FCFA payés avec $moyen',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Mode démonstration (sans intégration API)',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // ferme la popup
              Navigator.pop(context); // ferme l'écran paiement
              widget.onSuccess();     // exécute le callback (enregistrement commande)
            },
            child: const Text(
              'Terminer',
              style: TextStyle(color: Color(0xFF6C63FF)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FF),
      appBar: AppBar(
        title: const Text('Choisir un moyen de paiement'),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text('Montant à payer', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.montant.toStringAsFixed(0)} FCFA',
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(widget.description, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text('💳 Moyens de paiement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _boutonSimulation('Wave', '🌊', const Color(0xFF1DC7F5)),
            const SizedBox(height: 12),
            _boutonSimulation('Orange Money', '🟠', const Color(0xFFFF6600)),
            const SizedBox(height: 12),
            _boutonSimulation('MTN Money', '💛', const Color(0xFFFFCC00), textColor: Colors.black),
            const SizedBox(height: 12),
            _boutonSimulation('Moov Money', '🔵', const Color(0xFF0066CC)),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mode démonstration : aucun paiement réel n\'est effectué.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _boutonSimulation(String nom, String emoji, Color couleur, {Color textColor = Colors.white}) {
    return GestureDetector(
      onTap: () => _simulerPaiement(nom),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: couleur.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: couleur.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 14),
            Text(nom, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}