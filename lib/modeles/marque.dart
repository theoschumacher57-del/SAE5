class Marque {
  final int id;
  final String nom;
  final num? prixMin;
  final num? prixMax;
  final int? anneeCreation;
  final String? pays;

  const Marque({
    required this.id,
    required this.nom,
    this.prixMin,
    this.prixMax,
    this.anneeCreation,
    this.pays,
  });

  factory Marque.fromMap(Map<String, dynamic> map) {
    return Marque(
      id: map['id'] as int,
      nom: map['nom'] as String,
      prixMin: map['prix_min'] as num?,
      prixMax: map['prix_max'] as num?,
      anneeCreation: map['annee_creation'] as int?,
      pays: map['pays'] as String?,
    );
  }
}