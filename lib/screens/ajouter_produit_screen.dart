import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class AjouterProduitScreen extends StatefulWidget {
  final Map<String, dynamic>? produitExistant;
  const AjouterProduitScreen({super.key, this.produitExistant});

  @override
  State<AjouterProduitScreen> createState() => _AjouterProduitScreenState();
}

class _AjouterProduitScreenState extends State<AjouterProduitScreen> {
  final _service = SupabaseService();
  final _nomController = TextEditingController();
  final _descController = TextEditingController();
  final _prixController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _stockController = TextEditingController();
  String _categorieSelectionnee = 'Robes';
  List<String> _taillesSelectionnees = [];
  bool _loading = false;

  final List<String> _categories = [
    'Robes', 'Hauts', 'Pantalons', 'Chaussures', 'Accessoires'
  ];
  final List<String> _toutesLesTailles = [
    'XS', 'S', 'M', 'L', 'XL', 'XXL',
    '36', '37', '38', '39', '40', '41', '42', '43', '44'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.produitExistant != null) {
      final p = widget.produitExistant!;
      _nomController.text = p['nom'] ?? '';
      _descController.text = p['description'] ?? '';
      _prixController.text = p['prix'].toString();
      _imageUrlController.text = p['image_url'] ?? '';
      _stockController.text = p['stock'].toString();
      _categorieSelectionnee = p['categorie'] ?? 'Robes';
      _taillesSelectionnees = List<String>.from(p['taille'] ?? []);
    }
  }

  Future<void> _sauvegarder() async {
    if (_nomController.text.isEmpty || _prixController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Remplis au moins le nom et le prix'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      if (widget.produitExistant != null) {
        await _service.modifierProduit(
          produitId: widget.produitExistant!['id'],
          nom: _nomController.text.trim(),
          description: _descController.text.trim(),
          prix: double.parse(_prixController.text),
          imageUrl: _imageUrlController.text.trim(),
          categorie: _categorieSelectionnee,
          tailles: _taillesSelectionnees,
          stock: int.tryParse(_stockController.text) ?? 0,
        );
      } else {
        await _service.ajouterProduit(
          nom: _nomController.text.trim(),
          description: _descController.text.trim(),
          prix: double.parse(_prixController.text),
          imageUrl: _imageUrlController.text.trim(),
          categorie: _categorieSelectionnee,
          tailles: _taillesSelectionnees,
          stock: int.tryParse(_stockController.text) ?? 0,
        );
      }
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.produitExistant != null
                ? 'Produit modifié !'
                : 'Produit ajouté !'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
      );
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _nomController.dispose();
    _descController.dispose();
    _prixController.dispose();
    _imageUrlController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          widget.produitExistant != null ? 'Modifier produit' : 'Ajouter un produit',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF6C63FF),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Aperçu image
            if (_imageUrlController.text.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  _imageUrlController.text,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(),
                ),
              ),
            const SizedBox(height: 16),
            _card(children: [
              _champ(_nomController, 'Nom du produit', Icons.label_outline),
              const SizedBox(height: 12),
              _champ(_descController, 'Description', Icons.description_outlined,
                  maxLines: 3),
              const SizedBox(height: 12),
              _champ(_imageUrlController, 'URL de l\'image', Icons.image_outlined,
                  onChanged: (v) => setState(() {})),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _champ(_prixController, 'Prix (FCFA)',
                        Icons.attach_money, isNumber: true),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _champ(_stockController, 'Stock',
                        Icons.inventory, isNumber: true),
                  ),
                ],
              ),
            ]),
            const SizedBox(height: 12),
            _card(children: [
              const Text('Catégorie',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final sel = cat == _categorieSelectionnee;
                  return GestureDetector(
                    onTap: () => setState(() => _categorieSelectionnee = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: sel ? const Color(0xFF6C63FF) : Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(cat,
                          style: TextStyle(
                            color: sel ? Colors.white : Colors.grey[700],
                            fontWeight: FontWeight.w600,
                          )),
                    ),
                  );
                }).toList(),
              ),
            ]),
            const SizedBox(height: 12),
            _card(children: [
              const Text('Tailles disponibles',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _toutesLesTailles.map((taille) {
                  final sel = _taillesSelectionnees.contains(taille);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (sel) {
                          _taillesSelectionnees.remove(taille);
                        } else {
                          _taillesSelectionnees.add(taille);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: sel ? const Color(0xFF6C63FF) : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: sel ? const Color(0xFF6C63FF) : Colors.grey[300]!,
                        ),
                      ),
                      child: Text(taille,
                          style: TextStyle(
                            color: sel ? Colors.white : Colors.grey[700],
                            fontWeight: FontWeight.w600,
                          )),
                    ),
                  );
                }).toList(),
              ),
            ]),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _sauvegarder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        widget.produitExistant != null
                            ? 'Enregistrer les modifications'
                            : 'Ajouter le produit',
                        style: const TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _champ(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
    bool isNumber = false,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF6C63FF)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF6C63FF)),
        ),
      ),
    );
  }
}