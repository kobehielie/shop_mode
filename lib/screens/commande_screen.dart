import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/supabase_service.dart';
import '../models/produit.dart';
import 'paiement_screen.dart';

class CommandeScreen extends StatefulWidget {
  final List<Map<String, dynamic>> panier;
  final VoidCallback onCommandeReussie; // pour vider le panier

  const CommandeScreen({super.key, required this.panier, required this.onCommandeReussie});

  @override
  State<CommandeScreen> createState() => _CommandeScreenState();
}

class _CommandeScreenState extends State<CommandeScreen> {
  final _nomController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _adresseController = TextEditingController();
  final SupabaseService _service = SupabaseService();
  final MapController _mapController = MapController();

  LatLng _position = const LatLng(5.3600, -4.0083);
  Map<String, dynamic>? _meteo;
  bool _loading = false;
  bool _chargementMeteo = false;

  @override
  void initState() {
    super.initState();
    _obtenirPosition();
  }

  Future<void> _obtenirPosition() async {
    try {
      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
      Position pos = await Geolocator.getCurrentPosition();
      setState(() {
        _position = LatLng(pos.latitude, pos.longitude);
      });
      _mapController.move(_position, 13);
      _chargerMeteo(_position.latitude, _position.longitude);
    } catch (e) {
      _chargerMeteo(_position.latitude, _position.longitude);
    }
  }

  Future<void> _chargerMeteo(double lat, double lon) async {
    setState(() => _chargementMeteo = true);
    try {
      final url = 'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=a3157758aab3464f612df05ee18dea7c&units=metric&lang=fr';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        setState(() => _meteo = json.decode(response.body));
      }
    } catch (e) {}
    setState(() => _chargementMeteo = false);
  }

  double get _total => widget.panier.fold(0, (sum, item) => sum + (item['produit'] as Produit).prix * item['quantite']);

  Future<void> _enregistrerCommande() async {
    setState(() => _loading = true);
    try {
      await _service.creerCommande(
        clientNom: _nomController.text,
        clientTelephone: _telephoneController.text,
        adresseLivraison: _adresseController.text,
        latitude: _position.latitude,
        longitude: _position.longitude,
        total: _total,
        items: widget.panier.map((item) => {
          'produit_id': (item['produit'] as Produit).id,
          'quantite': item['quantite'],
          'taille': item['taille'],
          'prix_unitaire': (item['produit'] as Produit).prix,
        }).toList(),
      );
      if (mounted) {
        widget.onCommandeReussie(); // vide le panier
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Commande enregistrée avec succès !'), backgroundColor: Colors.green),
        );
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l\'enregistrement: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _lancerPaiement() {
    // Validation des champs
    if (_nomController.text.isEmpty || _telephoneController.text.isEmpty || _adresseController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs'), backgroundColor: Colors.red),
      );
      return;
    }
    // Ouvrir l'écran de paiement (simulation)
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaiementScreen(
          montant: _total,
          description: 'Commande Mode Boutique',
          onSuccess: () => _enregistrerCommande(),
        ),
      ),
    );
  }

  Widget _carteMeteo() {
    if (_chargementMeteo) return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
    if (_meteo == null) return const SizedBox();

    final temp = _meteo!['main']['temp'].round();
    final description = _meteo!['weather'][0]['description'];
    final icon = _meteo!['weather'][0]['main'];

    IconData iconeMeteo = Icons.wb_sunny;
    Color couleurMeteo = Colors.orange;
    if (icon == 'Rain') {
      iconeMeteo = Icons.water_drop;
      couleurMeteo = Colors.blue;
    } else if (icon == 'Clouds') {
      iconeMeteo = Icons.cloud;
      couleurMeteo = Colors.grey;
    } else if (icon == 'Thunderstorm') {
      iconeMeteo = Icons.thunderstorm;
      couleurMeteo = Colors.purple;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: couleurMeteo.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: couleurMeteo.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(iconeMeteo, color: couleurMeteo, size: 32),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$temp°C — $description', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('Météo au point de livraison', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF6C63FF)),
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
        title: const Text('Finaliser la commande', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF6C63FF),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🛒 Résumé commande', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  ...widget.panier.map((item) {
                    final produit = item['produit'] as Produit;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${produit.nom} x${item['quantite']}'),
                          Text('${(produit.prix * item['quantite']).toStringAsFixed(0)} FCFA', style: const TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold)),
                        ],
                      ),
                    );
                  }),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('${_total.toStringAsFixed(0)} FCFA', style: const TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold, fontSize: 18)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('📋 Vos informations', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            TextField(controller: _nomController, decoration: _inputDeco('Nom complet', Icons.person_outline)),
            const SizedBox(height: 12),
            TextField(controller: _telephoneController, keyboardType: TextInputType.phone, decoration: _inputDeco('Téléphone', Icons.phone_outlined)),
            const SizedBox(height: 12),
            TextField(controller: _adresseController, decoration: _inputDeco('Adresse de livraison', Icons.location_on_outlined)),
            const SizedBox(height: 16),
            const Text('📍 Point de livraison', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 220,
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _position,
                    initialZoom: 13,
                    onTap: (tapPosition, point) {
                      setState(() => _position = point);
                      _chargerMeteo(point.latitude, point.longitude);
                    },
                  ),
                  children: [
                    TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.shop_mode',
          ),
                    MarkerLayer(markers: [Marker(point: _position, child: const Icon(Icons.location_pin, color: Colors.red, size: 40))]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text('💡 Appuie sur la carte pour changer le point de livraison', style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 12),
            _carteMeteo(),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _lancerPaiement,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Confirmer la commande', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}