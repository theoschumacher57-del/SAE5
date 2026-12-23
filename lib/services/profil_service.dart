import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';
import '../modeles/Profil.dart';

class ProfilService {
  final _supabase = Supabase.instance.client;
  final _auth = AuthService();
  static const _table = 'profiles';

  Future<Profil?> charger() async {
    final user = _auth.utilisateur;
    if (user == null) return null;

    final data = await _supabase
        .from(_table)
        .select()
        .eq('user_id', user.id)
        .maybeSingle();
    return data == null ? null : Profil.fromMap(data);
  }

  Future<bool> enregistrer(Profil profil) async {
    final user = _auth.utilisateur;
    if (user == null) return false;

    final resultat = await _supabase.from(_table).update({
      ...profil.toMap(),
      'updated': DateTime.now().toIso8601String(),
    }).eq('user_id', user.id).select();
    return resultat.isNotEmpty;
  }
}