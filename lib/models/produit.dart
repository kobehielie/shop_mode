class Produit {
  final String id;
  final String nom;
  final String description;
  final double prix;
  final String imageUrl;
  final String categorie;
  final List<String> taille;
  final int stock;

  Produit({
    required this.id,
    required this.nom,
    required this.description,
    required this.prix,
    required this.imageUrl,
    required this.categorie,
    required this.taille,
    required this.stock,
  });

  factory Produit.fromJson(Map<String, dynamic> json) {
    return Produit(
      id: json['id'],
      nom: json['nom'],
      description: json['description'] ?? '',
      prix: (json['prix'] as num).toDouble(),
      imageUrl: json['image_url'] ?? '',
      categorie: json['categorie'] ?? '',
      taille: List<String>.from(json['taille'] ?? []),
      stock: json['stock'] ?? 0,
    );
  }
}