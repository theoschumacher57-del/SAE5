import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';
import '../modeles/scan.dart';

class ScanService {
  final _supabase = Supabase.instance.client;
  final _auth = AuthService();

  static const _tableHistorique = 'history';
  static const _tableMarques = 'marques';
  static const _dossierPhotos = 'scans';

  // Tous les scans de l'utilisateur, du plus récent au plus ancien
  Future<List<Scan>> charger() async {
    final user = _auth.utilisateur;
    if (user == null) return [];

    final data = await _supabase
        .from(_tableHistorique)
        .select('*, marques(*)')
        .eq('user_id', user.id)
        .order('scanned_at', ascending: false);
    return data.map((ligne) => Scan.fromMap(ligne)).toList();
  }

  // Enregistre un nouveau scan : la photo, puis la ligne dans l'historique
  Future<void> sauvegarder({
    required Uint8List image,
    double? score,
    String? classeMarque,
    double? scoreMarque,
  }) async {
    final user = _auth.utilisateur;
    if (user == null) throw Exception('utilisateur non connecté');

    final chemin = '${user.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _supabase.storage.from(_dossierPhotos).uploadBinary(chemin, image);
    final imageUrl = _supabase.storage.from(_dossierPhotos).getPublicUrl(chemin);

    final marqueId = classeMarque == null ? null : await _trouverMarque(classeMarque);

    await _supabase.from(_tableHistorique).insert({
      'user_id': user.id,
      'score': score,
      'image_url': imageUrl,
      'marque_id': marqueId,
      'score_marque': scoreMarque,
    });
  }

  // Supprime un scan : la ligne dans la base, puis sa photo
  Future<void> supprimer(Scan scan) async {
    final supprimees = await _supabase
        .from(_tableHistorique)
        .delete()
        .eq('id', scan.id)
        .select();
    if (supprimees.isEmpty) throw Exception('aucune ligne supprimée');

    final imageUrl = scan.imageUrl;
    if (imageUrl != null) {
      final chemin = imageUrl.split('/$_dossierPhotos/').last;
      await _supabase.storage.from(_dossierPhotos).remove([chemin]);
    }
  }

  // Cherche l'id de la marque dans la table "marques" à partir de sa classe IA
  Future<int?> _trouverMarque(String classe) async {
    final ligne = await _supabase
        .from(_tableMarques)
        .select('id')
        .eq('class_name', classe)
        .maybeSingle();
    return ligne?['id'] as int?;
  }
}