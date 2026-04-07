import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/produit.dart';

class SupabaseService {
  final supabase = Supabase.instance.client;

  // ==================== AUTH ====================

  // Utilisateur connecté
  dynamic get currentUser => supabase.auth.currentUser;

  // Inscription email/mot de passe
  Future<Map<String, dynamic>> inscrire({
    required String email,
    required String password,
    required String nom,
    required String role,
  }) async {
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': nom},
    );

    if (response.user != null) {
      await supabase.from('profils').upsert({
        'id': response.user!.id,
        'email': email,
        'nom': nom,
        'role': role,
      });
    }

    return {'user': response.user, 'role': role};
  }

  // Connexion email/mot de passe
  Future<String> connecter({
    required String email,
    required String password,
  }) async {
    final response = await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final profil = await supabase
        .from('profils')
        .select('role')
        .eq('id', response.user!.id)
        .maybeSingle();

    return profil?['role'] ?? 'acheteur';
  }

  // Connexion Google
  Future<void> connecterAvecGoogle(String redirectTo) async {
    await supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectTo,
    );
  }

  // Récupérer le rôle de l'utilisateur connecté
  Future<String> getRoleUtilisateur(String userId) async {
    final profil = await supabase
        .from('profils')
        .select('role')
        .eq('id', userId)
        .maybeSingle();

    return profil?['role'] ?? 'acheteur';
  }

  // Déconnexion
  Future<void> deconnecter() async {
    await supabase.auth.signOut();
  }

  // Écouter les changements d'auth
  Stream<AuthState> ecouterAuth() {
    return supabase.auth.onAuthStateChange;
  }

  // ==================== PRODUITS ====================

  // Récupérer tous les produits
  Future<List<Produit>> getProduits() async {
    final response = await supabase
        .from('produits')
        .select()
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => Produit.fromJson(item))
        .toList();
  }

  // Récupérer produits par catégorie
  Future<List<Produit>> getProduitsByCategorie(String categorie) async {
    final response = await supabase
        .from('produits')
        .select()
        .eq('categorie', categorie);

    return (response as List)
        .map((item) => Produit.fromJson(item))
        .toList();
  }

  // Ajouter un produit (vendeur)
  Future<void> ajouterProduit({
    required String nom,
    required String description,
    required double prix,
    required String imageUrl,
    required String categorie,
    required List<String> tailles,
    required int stock,
  }) async {
    await supabase.from('produits').insert({
      'nom': nom,
      'description': description,
      'prix': prix,
      'image_url': imageUrl,
      'categorie': categorie,
      'taille': tailles,
      'stock': stock,
    });
  }

  // Supprimer un produit (vendeur)
  Future<void> supprimerProduit(String produitId) async {
    await supabase.from('produits').delete().eq('id', produitId);
  }

  // ==================== COMMANDES ====================

  // Créer une commande
  Future<String> creerCommande({
    required String clientNom,
    required String clientTelephone,
    required String adresseLivraison,
    required double latitude,
    required double longitude,
    required double total,
    required List<Map<String, dynamic>> items,
  }) async {
    final commande = await supabase.from('commandes').insert({
      'client_nom': clientNom,
      'client_telephone': clientTelephone,
      'adresse_livraison': adresseLivraison,
      'latitude': latitude,
      'longitude': longitude,
      'total': total,
      'statut': 'en_attente',
    }).select().single();

    final commandeId = commande['id'];

    for (var item in items) {
      await supabase.from('commande_items').insert({
        'commande_id': commandeId,
        'produit_id': item['produit_id'],
        'quantite': item['quantite'],
        'taille': item['taille'],
        'prix_unitaire': item['prix_unitaire'],
      });
    }

    return commandeId;
  }

  Future<void> modifierProduit({
  required String produitId,
  required String nom,
  required String description,
  required double prix,
  required String imageUrl,
  required String categorie,
  required List<String> tailles,
  required int stock,
}) async {
  await supabase.from('produits').update({
    'nom': nom,
    'description': description,
    'prix': prix,
    'image_url': imageUrl,
    'categorie': categorie,
    'taille': tailles,
    'stock': stock,
  }).eq('id', produitId);
}

  // Récupérer les commandes (vendeur)
  Future<List<Map<String, dynamic>>> getCommandes() async {
    final response = await supabase
        .from('commandes')
        .select()
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  // Mettre à jour le statut d'une commande
  Future<void> updateStatutCommande({
    required String commandeId,
    required String statut,
  }) async {
    await supabase
        .from('commandes')
        .update({'statut': statut})
        .eq('id', commandeId);
  }

  // Écouter les changements de statut d'une commande (temps réel)
  Stream<List<Map<String, dynamic>>> ecouterCommande(String commandeId) {
    return supabase
        .from('commandes')
        .stream(primaryKey: ['id'])
        .eq('id', commandeId)
        .map((data) => List<Map<String, dynamic>>.from(data));
  }
}
