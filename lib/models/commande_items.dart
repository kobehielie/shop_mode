class CommandeItems {
    final String id ;
    final String commande_id ;
    final String produit_id ;
    final int quantite;
    final String taille;
    final double prix_unitaire;
    CommandeItems({
      required this.id,
      required this.commande_id,
      required this.produit_id,
      required this.quantite,
      required this.taille,
      required this.prix_unitaire,
    });
    factory CommandeItems.fromJson(Map <String,dynamic> json){
        return CommandeItems(
            id: json['id'],
            commande_id: json['commande_id'],
            produit_id: json['produit_id'],
            quantite: json['quantite'],
            taille: json['taille'],
            prix_unitaire: (json['prix_unitaire'] as num).toDouble(),
        );
    }

}