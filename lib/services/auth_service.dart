import 'package:supabase_flutter/supabase_flutter.dart';
import '../modeles/Profil.dart';

class AuthService {
  final _auth = Supabase.instance.client.auth;

  User? get utilisateur => _auth.currentUser;

  String get email => utilisateur?.email ?? '';

  Future<void> connexion(String email, String motDePasse) async {
    await _auth.signInWithPassword(email: email, password: motDePasse);
  }

  Future<bool> inscription({
    required String email,
    required String motDePasse,
    required Profil profil,
  }) async {
    final reponse = await _auth.signUp(
      email: email,
      password: motDePasse,
      data: profil.toMap(),
    );
    return reponse.user != null;
  }

  Future<void> changerMotDePasse(String nouveau) async {
    await _auth.updateUser(UserAttributes(password: nouveau));
  }
}