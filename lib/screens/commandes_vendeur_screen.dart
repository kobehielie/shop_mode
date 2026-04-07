import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CommandesVendeurScreen extends StatefulWidget {
  const CommandesVendeurScreen({super.key});

  @override
  State<CommandesVendeurScreen> createState() =>
      _CommandesVendeurScreenState();
}

class _CommandesVendeurScreenState extends State<CommandesVendeurScreen> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _commandes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _chargerCommandes();
  }

  Future<void> _chargerCommandes() async {
    final data = await supabase
        .from('commandes')
        .select()
        .order('created_at', ascending: false);

    setState(() {
      _commandes = List<Map<String, dynamic>>.from(data);
      _loading = false;
    });
  }

  Future<void> _changerStatut(String id, String statut) async {
    await supabase
        .from('commandes')
        .update({'statut': statut})
        .eq('id', id);
    _chargerCommandes();
  }

  Color _couleurStatut(String statut) {
    switch (statut) {
      case 'en_attente':
        return Colors.orange;
      case 'en_livraison':
        return Colors.blue;
      case 'livree':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Commandes',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF6C63FF),
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)))
          : _commandes.isEmpty
              ? const Center(child: Text('Aucune commande'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _commandes.length,
                  itemBuilder: (context, index) {
                    final c = _commandes[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  c['client_nom'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _couleurStatut(
                                            c['statut'] ?? 'en_attente')
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    c['statut'] ?? 'en_attente',
                                    style: TextStyle(
                                      color: _couleurStatut(
                                          c['statut'] ?? 'en_attente'),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('📞 ${c['client_telephone'] ?? ''}'),
                            Text('📍 ${c['adresse_livraison'] ?? ''}'),
                            Text(
                              '💰 ${c['total']?.toString() ?? '0'} FCFA',
                              style: const TextStyle(
                                color: Color(0xFF6C63FF),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Boutons changement statut
                            Row(
                              children: [
                                if (c['statut'] == 'en_attente')
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => _changerStatut(
                                          c['id'], 'en_livraison'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8)),
                                      ),
                                      child: const Text('En livraison'),
                                    ),
                                  ),
                                if (c['statut'] == 'en_livraison') ...[
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => _changerStatut(
                                          c['id'], 'livree'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8)),
                                      ),
                                      child: const Text('Livrée ✓'),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}