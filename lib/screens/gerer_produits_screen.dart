import 'package:flutter/material.dart';
import '../models/produit.dart';
import '../services/supabase_service.dart';

class GererProduitsScreen extends StatefulWidget {
  const GererProduitsScreen({super.key});

  @override
  State<GererProduitsScreen> createState() => _GererProduitsScreenState();
}

class _GererProduitsScreenState extends State<GererProduitsScreen> {
  final SupabaseService _service = SupabaseService();
  List<Produit> _produits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _chargerProduits();
  }

  Future<void> _chargerProduits() async {
    try {
      final produits = await _service.getProduits();
      setState(() {
        _produits = produits;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _supprimerProduit(String id) async {
    await _service.supprimerProduit(id);
    _chargerProduits();
  }

  void _afficherFormulaire({Produit? produit}) {
    final nomCtrl = TextEditingController(text: produit?.nom ?? '');
    final descCtrl = TextEditingController(text: produit?.description ?? '');
    final prixCtrl = TextEditingController(
        text: produit?.prix.toString() ?? '');
    final imageCtrl = TextEditingController(text: produit?.imageUrl ?? '');
    final stockCtrl = TextEditingController(
        text: produit?.stock.toString() ?? '');
    String categorie = produit?.categorie ?? 'Robes';
    List<String> tailles = produit?.taille ?? [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16, right: 16, top: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  produit == null ? 'Ajouter un produit' : 'Modifier le produit',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nomCtrl,
                  decoration: _inputDeco('Nom du produit'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: _inputDeco('Description'),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: prixCtrl,
                  decoration: _inputDeco('Prix (FCFA)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: imageCtrl,
                  decoration: _inputDeco('URL de l\'image'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: stockCtrl,
                  decoration: _inputDeco('Stock'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: categorie,
                  decoration: _inputDeco('Catégorie'),
                  items: ['Robes', 'Hauts', 'Pantalons', 'Chaussures', 'Accessoires']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) => categorie = val!,
                ),
                const SizedBox(height: 12),
                // Tailles
                Wrap(
                  spacing: 8,
                  children: ['XS', 'S', 'M', 'L', 'XL', 'XXL',
                      '36', '38', '40', '42', '44'].map((t) {
                    final selected = tailles.contains(t);
                    return FilterChip(
                      label: Text(t),
                      selected: selected,
                      onSelected: (val) {
                        setModalState(() {
                          if (val) {
                            tailles.add(t);
                          } else {
                            tailles.remove(t);
                          }
                        });
                      },
                      selectedColor: const Color(0xFF6C63FF),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : Colors.black,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (produit == null) {
                        await _service.ajouterProduit(
                          nom: nomCtrl.text,
                          description: descCtrl.text,
                          prix: double.tryParse(prixCtrl.text) ?? 0,
                          imageUrl: imageCtrl.text,
                          categorie: categorie,
                          tailles: tailles,
                          stock: int.tryParse(stockCtrl.text) ?? 0,
                        );
                      } else {
                        await _service.modifierProduit(
                          produitId: produit.id,
                          nom: nomCtrl.text,
                          description: descCtrl.text,
                          prix: double.tryParse(prixCtrl.text) ?? 0,
                          imageUrl: imageCtrl.text,
                          categorie: categorie,
                          tailles: tailles,
                          stock: int.tryParse(stockCtrl.text) ?? 0,
                        );
                      }
                      if (mounted) Navigator.pop(context);
                      _chargerProduits();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(produit == null ? 'Ajouter' : 'Modifier'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF6C63FF)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Mes produits',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF6C63FF),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _afficherFormulaire(),
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)))
          : _produits.isEmpty
              ? const Center(child: Text('Aucun produit'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _produits.length,
                  itemBuilder: (context, index) {
                    final p = _produits[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: p.imageUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  p.imageUrl,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                      Icons.checkroom,
                                      color: Color(0xFF6C63FF)),
                                ),
                              )
                            : const Icon(Icons.checkroom,
                                color: Color(0xFF6C63FF)),
                        title: Text(p.nom,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            '${p.prix.toStringAsFixed(0)} FCFA • Stock: ${p.stock}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  color: Color(0xFF6C63FF)),
                              onPressed: () =>
                                  _afficherFormulaire(produit: p),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red),
                              onPressed: () => _supprimerProduit(p.id),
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