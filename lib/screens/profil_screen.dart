import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import '../services/supabase_service.dart';

class ProfilScreen extends StatefulWidget {
  final Map<String, dynamic>? profil;
  const ProfilScreen({super.key, this.profil});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final SupabaseService _service = SupabaseService();
  final _nomController = TextEditingController();
  bool _editing = false;
  Map<String, dynamic>? _profil;

  @override
  void initState() {
    super.initState();
    _profil = widget.profil;
    _nomController.text = _profil?['nom'] ?? '';
    if (_profil == null) _chargerProfil();
  }

  Future<void> _chargerProfil() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    final data = await Supabase.instance.client
        .from('profils')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    setState(() {
      _profil = data;
      _nomController.text = _profil?['nom'] ?? '';
    });
  }

  Future<void> _sauvegarder() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    await Supabase.instance.client
        .from('profils')
        .update({'nom': _nomController.text})
        .eq('id', user.id);
    setState(() {
      _profil?['nom'] = _nomController.text;
      _editing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final role = _profil?['role'] ?? 'acheteur';
    final isVendeur = role == 'vendeur';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Mon Profil',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF6C63FF),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(_editing ? Icons.close : Icons.edit,
                color: Colors.white),
            onPressed: () => setState(() => _editing = !_editing),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundColor:
                      const Color(0xFF6C63FF).withOpacity(0.15),
                  child: Icon(
                    isVendeur ? Icons.store : Icons.person,
                    size: 55,
                    color: const Color(0xFF6C63FF),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isVendeur
                    ? Colors.teal.withOpacity(0.1)
                    : const Color(0xFF6C63FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isVendeur ? 'Vendeur' : 'Acheteur',
                style: TextStyle(
                  color: isVendeur
                      ? Colors.teal
                      : const Color(0xFF6C63FF),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _editing
                      ? TextField(
                          controller: _nomController,
                          decoration: InputDecoration(
                            labelText: 'Nom complet',
                            prefixIcon: const Icon(
                                Icons.person_outline,
                                color: Color(0xFF6C63FF)),
                            border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                  color: Color(0xFF6C63FF)),
                            ),
                          ),
                        )
                      : _infoTile(Icons.person_outline, 'Nom',
                          _profil?['nom'] ?? 'Non défini'),
                  const SizedBox(height: 16),
                  _infoTile(Icons.email_outlined, 'Email',
                      _profil?['email'] ?? ''),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_editing) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _sauvegarder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Enregistrer',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await _service.deconnecter();
                  if (mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const LoginScreen()),
                    );
                  }
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Se déconnecter',
                    style:
                        TextStyle(color: Colors.red, fontSize: 16)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String valeur) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF6C63FF)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: Colors.grey, fontSize: 12)),
            Text(valeur,
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }
}