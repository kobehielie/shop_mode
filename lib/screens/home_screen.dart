import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/produit.dart';
import '../services/supabase_service.dart';
import 'panier_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SupabaseService _service = SupabaseService();
  List<Produit> _produits = [];
  List<Produit> _produitsFiltres = [];
  List<Map<String, dynamic>> _panier = [];
  List<String> _wishlist = [];
  String _categorieSelectionnee = 'Tous';
  String _recherche = '';
  bool _loading = true;
  int _currentIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  final PageController _banniereController = PageController();
  int _bannierePage = 0;

  final List<String> _categories = [
    'Tous', 'Robes', 'Hauts', 'Pantalons', 'Chaussures', 'Accessoires'
  ];

  final List<Map<String, dynamic>> _bannieres = [
    {
      'titre': '🔥 Soldes d\'été',
      'sous': 'Jusqu\'à -50% sur tout',
      'couleurs': [Color(0xFF6C63FF), Color(0xFFFF6584)],
    },
    {
      'titre': '✨ Nouvelle collection',
      'sous': 'Découvrez les tendances 2026',
      'couleurs': [Color(0xFFFF6584), Color(0xFFFFAA00)],
    },
    {
      'titre': '🚚 Livraison gratuite',
      'sous': 'Pour toute commande +20 000 FCFA',
      'couleurs': [Color(0xFF00C9A7), Color(0xFF6C63FF)],
    },
  ];

  final List<Map<String, dynamic>> _stories = [
    {'nom': 'Robes', 'icone': '👗', 'couleur': Color(0xFFFF6584)},
    {'nom': 'Hauts', 'icone': '👕', 'couleur': Color(0xFF6C63FF)},
    {'nom': 'Pantalons', 'icone': '👖', 'couleur': Color(0xFFFFAA00)},
    {'nom': 'Chaussures', 'icone': '👠', 'couleur': Color(0xFF00C9A7)},
    {'nom': 'Accessoires', 'icone': '👜', 'couleur': Color(0xFFFF6584)},
  ];

  @override
  void initState() {
    super.initState();
    _chargerProduits();
    _demarrerBanniere();
  }

  void _demarrerBanniere() {
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      final next = (_bannierePage + 1) % _bannieres.length;
      _banniereController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      _demarrerBanniere();
    });
  }

  Future<void> _chargerProduits() async {
    try {
      final produits = await _service.getProduits();
      setState(() {
        _produits = produits;
        _produitsFiltres = produits;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _filtrer(String categorie) {
    setState(() {
      _categorieSelectionnee = categorie;
      _appliquerFiltres();
    });
  }

  void _appliquerFiltres() {
    _produitsFiltres = _produits.where((p) {
      final matchCategorie = _categorieSelectionnee == 'Tous' ||
          p.categorie == _categorieSelectionnee;
      final matchRecherche = _recherche.isEmpty ||
          p.nom.toLowerCase().contains(_recherche.toLowerCase());
      return matchCategorie && matchRecherche;
    }).toList();
  }

  void _toggleWishlist(String id) {
    setState(() {
      if (_wishlist.contains(id)) {
        _wishlist.remove(id);
      } else {
        _wishlist.add(id);
      }
    });
  }

  void _ajouterAuPanier(Produit produit, String taille) {
    setState(() {
      final index = _panier.indexWhere(
        (item) => item['produit'].id == produit.id && item['taille'] == taille,
      );
      if (index >= 0) {
        _panier[index]['quantite']++;
      } else {
        _panier.add({'produit': produit, 'taille': taille, 'quantite': 1});
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text('${produit.nom} ajouté ! 🛍️'),
          ],
        ),
        backgroundColor: const Color(0xFF6C63FF),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _afficherTailles(Produit produit) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              produit.nom,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '${produit.prix.toStringAsFixed(0)} FCFA',
              style: const TextStyle(
                  color: Color(0xFF6C63FF), fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('Choisir une taille',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: produit.taille.map((taille) {
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    _ajouterAuPanier(produit, taille);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      taille,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ─── ÉCRAN ACCUEIL ────────────────────────────────────

  Widget _ecranAccueil() {
    final totalPanier =
        _panier.fold<int>(0, (s, i) => s + (i['quantite'] as int));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FF),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 0,
            floating: true,
            backgroundColor: Colors.white,
            elevation: 0,
            title: Row(
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                  ).createShader(bounds),
                  child: const Text(
                    'Mode Boutique',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ),
                const Spacer(),
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_bag_outlined,
                          color: Color(0xFF6C63FF)),
                      onPressed: () => setState(() => _currentIndex = 2),
                    ),
                    if (totalPanier > 0)
                      Positioned(
                        right: 6, top: 6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF6584),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$totalPanier',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Recherche
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 10),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) {
                        setState(() {
                          _recherche = val;
                          _appliquerFiltres();
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Rechercher un produit...',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        prefixIcon: const Icon(Icons.search,
                            color: Color(0xFF6C63FF)),
                        suffixIcon: _recherche.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close,
                                    color: Colors.grey),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _recherche = '';
                                    _appliquerFiltres();
                                  });
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Bannière animée
                SizedBox(
                  height: 160,
                  child: PageView.builder(
                    controller: _banniereController,
                    onPageChanged: (i) =>
                        setState(() => _bannierePage = i),
                    itemCount: _bannieres.length,
                    itemBuilder: (context, i) {
                      final b = _bannieres[i];
                      return Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: b['couleurs'],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                b['titre'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                b['sous'],
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 14),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color:
                                      Colors.white.withOpacity(0.25),
                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Découvrir →',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Indicateurs bannière
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_bannieres.length, (i) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _bannierePage == i ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _bannierePage == i
                            ? const Color(0xFF6C63FF)
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 20),

                // Stories catégories
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Catégories',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _stories.length,
                    itemBuilder: (context, i) {
                      final s = _stories[i];
                      return GestureDetector(
                        onTap: () => _filtrer(s['nom']),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6),
                          child: Column(
                            children: [
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      (s['couleur'] as Color)
                                          .withOpacity(0.8),
                                      s['couleur'] as Color,
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: (s['couleur'] as Color)
                                          .withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(s['icone'],
                                      style: const TextStyle(
                                          fontSize: 26)),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                s['nom'],
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // Filtres pills
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    itemBuilder: (context, i) {
                      final cat = _categories[i];
                      final selected = cat == _categorieSelectionnee;
                      return GestureDetector(
                        onTap: () => _filtrer(cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18),
                          decoration: BoxDecoration(
                            gradient: selected
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF6C63FF),
                                      Color(0xFFFF6584)
                                    ],
                                  )
                                : null,
                            color: selected ? null : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              cat,
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : Colors.grey[700],
                                fontWeight: selected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Titre produits
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Produits',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${_produitsFiltres.length} articles',
                        style: TextStyle(
                            color: Colors.grey[500], fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),

          // Grille produits
          _loading
              ? const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(
                          color: Color(0xFF6C63FF)),
                    ),
                  ),
                )
              : _produitsFiltres.isEmpty
                  ? SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            children: [
                              const Text('😕',
                                  style: TextStyle(fontSize: 50)),
                              const SizedBox(height: 12),
                              Text(
                                'Aucun produit trouvé',
                                style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildProduitCard(
                              _produitsFiltres[index]),
                          childCount: _produitsFiltres.length,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: 280,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                      ),
                    ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  // ─── CARTE PRODUIT ────────────────────────────────────

  Widget _buildProduitCard(Produit produit) {
    final estFavori = _wishlist.contains(produit.id);
    final remise = (produit.prix * 0.2).round();
    final ancienPrix = produit.prix + remise;

    return GestureDetector(
      onTap: () => produit.taille.isEmpty
          ? _ajouterAuPanier(produit, '')
          : _afficherTailles(produit),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 150,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16)),
                    child: produit.imageUrl.isNotEmpty
                        ? Image.network(
                            produit.imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 150,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey[100],
                              child: const Icon(Icons.checkroom,
                                  color: Colors.grey, size: 50),
                            ),
                          )
                        : Container(
                            color: Colors.grey[100],
                            width: double.infinity,
                            height: 150,
                            child: const Icon(Icons.checkroom,
                                color: Colors.grey, size: 50),
                          ),
                  ),
                  Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF6584), Color(0xFFFFAA00)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '-20%',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6, right: 6,
                    child: GestureDetector(
                      onTap: () => _toggleWishlist(produit.id),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                blurRadius: 4),
                          ],
                        ),
                        child: Icon(
                          estFavori
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: estFavori ? Colors.red : Colors.grey,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    produit.nom,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${produit.prix.toStringAsFixed(0)} F',
                        style: const TextStyle(
                          color: Color(0xFF6C63FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${ancienPrix.toStringAsFixed(0)} F',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text(
                        'Ajouter 🛍️',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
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

  // ─── ÉCRAN WISHLIST ───────────────────────────────────

  Widget _ecranWishlist() {
    final favoris =
        _produits.where((p) => _wishlist.contains(p.id)).toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          '❤️ Mes Favoris',
          style: TextStyle(
              color: Colors.black87, fontWeight: FontWeight.bold),
        ),
      ),
      body: favoris.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('💔', style: TextStyle(fontSize: 60)),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun favori pour l\'instant',
                    style:
                        TextStyle(color: Colors.grey[500], fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Appuie sur ❤️ pour ajouter un produit',
                    style:
                        TextStyle(color: Colors.grey[400], fontSize: 13),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 280,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: favoris.length,
              itemBuilder: (context, i) => _buildProduitCard(favoris[i]),
            ),
    );
  }

  // ─── ÉCRAN PANIER ─────────────────────────────────────

  Widget _ecranPanier() {
  return PanierScreen(
    panier: _panier,
    onPanierVide: () {
      setState(() {
        _panier.clear();
      });
    },
  );
}

  // ─── ÉCRAN PROFIL ─────────────────────────────────────

  Widget _ecranProfil() {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FF),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.person,
                          size: 50, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Mon Profil',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Acheteur',
                    style:
                        TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _statProfil('${_panier.length}', 'Panier',
                      Icons.shopping_bag),
                  const SizedBox(width: 12),
                  _statProfil(
                      '${_wishlist.length}', 'Favoris', Icons.favorite),
                  const SizedBox(width: 12),
                  _statProfil('0', 'Commandes', Icons.receipt),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _optionProfil(
                Icons.shopping_bag_outlined, 'Mes commandes', () {}),
            _optionProfil(Icons.favorite_outline, 'Mes favoris',
                () => setState(() => _currentIndex = 1)),
            _optionProfil(
                Icons.location_on_outlined, 'Mes adresses', () {}),
            _optionProfil(
                Icons.notifications_outlined, 'Notifications', () {}),
            _optionProfil(
                Icons.help_outline, 'Aide & Support', () {}),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: () async {
                  await Supabase.instance.client.auth.signOut();
                  if (mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Se déconnecter',
                    style:
                        TextStyle(color: Colors.red, fontSize: 16)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  minimumSize: const Size(double.infinity, 0),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _statProfil(String valeur, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.withOpacity(0.08), blurRadius: 8),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF6C63FF)),
            const SizedBox(height: 6),
            Text(valeur,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label,
                style:
                    TextStyle(color: Colors.grey[500], fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _optionProfil(
      IconData icon, String titre, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: Colors.grey.withOpacity(0.06), blurRadius: 6),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color:
                      const Color(0xFF6C63FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon,
                    color: const Color(0xFF6C63FF), size: 20),
              ),
              const SizedBox(width: 14),
              Text(titre,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              Icon(Icons.arrow_forward_ios,
                  size: 14, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  // ─── BUILD PRINCIPAL ──────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final screens = [
      _ecranAccueil(),
      _ecranWishlist(),
      _ecranPanier(),
      _ecranProfil(),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
                color: Colors.grey.withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, -2)),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          selectedItemColor: const Color(0xFF6C63FF),
          unselectedItemColor: Colors.grey[400],
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 11),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Accueil'),
            BottomNavigationBarItem(
                icon: Icon(Icons.favorite_outline),
                activeIcon: Icon(Icons.favorite),
                label: 'Favoris'),
            BottomNavigationBarItem(
                icon: Icon(Icons.shopping_bag_outlined),
                activeIcon: Icon(Icons.shopping_bag),
                label: 'Panier'),
            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profil'),
          ],
        ),
      ),
    );
  }
}