import '../outils/outils.dart';

class Profil {
  final String username;
  final String nom;
  final String prenom;
  final DateTime? dateNaissance;

  const Profil({
    this.username = '',
    this.nom = '',
    this.prenom = '',
    this.dateNaissance,
  });

  factory Profil.fromMap(Map<String, dynamic> map) {
    return Profil(
      username: (map['username'] ?? '') as String,
      nom: (map['name'] ?? '') as String,
      prenom: (map['firstname'] ?? '') as String,
      dateNaissance: DateTime.tryParse(map['birthdate'] ?? ''),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'name': nom,
      'firstname': prenom,
      'birthdate': dateNaissance?.formatBdd,
    };
  }

  String? get nomComplet {
    final complet = '$prenom $nom'.trim();
    if (complet.isNotEmpty) return complet;
    if (username.trim().isNotEmpty) return username.trim();
    return null;
  }
}