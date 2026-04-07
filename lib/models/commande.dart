class Commande {
    final String id ;
    final String client_nom;
    final int client_telephone;
    final String adresse_livraison;
    final double latitude;
    final double longitude;
    final double total;
    final String statut;
    final DateTime created_at;

    commande({
      required this.id,
      required this.client_nom,
      required this.client_telephone,
      required this.adresse_livraison,
      required this.latitude,
      required this.longitude,
      required this.total,
      required this.statut,
      required this.created_at,
    });

    factory commande.fromJson(Map<String , dynamic> json){
        return commande(
            id: json['id'],
            client_nom: json['client_nom'],
            client_telephone: json['client_telephone'], 
            adresse_livraison: json['adresse_livraison'],
            latitude: (json['latitude'] as num).toDouble(), 
            longitude: (json['longitude'] as num).toDouble(),
            total: (json['total'] as num).toDouble(),
            statut: json['statut'],
            created_at: DateTime.parse(json['created_at']),

        )
    }
}