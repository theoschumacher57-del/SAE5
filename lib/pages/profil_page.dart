import 'package:flutter/material.dart';
import 'infos_perso_page.dart';
import 'preferences_page.dart';
import '../app/traductions.dart';
import '../app/couleurs.dart';
import '../outils/outils.dart';
import '../widgets/barres.dart';
import '../modeles/Profil.dart';
import '../services/auth_service.dart';
import '../services/profil_service.dart';
 
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
 
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}
 
class _ProfilePageState extends State<ProfilePage> {
  final _profilService = ProfilService();
  final _auth = AuthService();
 
  bool _chargement = true;
  Profil? _profil;
 
  @override
  void initState() {
    super.initState();
    _chargerProfil();
  }
 
  // Lit la ligne de l'utilisateur connecté dans la table
  Future<void> _chargerProfil() async {
    try {
      final profil = await _profilService.charger();
      if (!mounted) return;
      setState(() {
        _profil = profil;
        _chargement = false;
      });
    } catch (e) {
      debugPrint('Erreur chargement profil : $e');
      if (!mounted) return;
      setState(() => _chargement = false);
    }
  }
 
  // "Prénom Nom", sinon le username, sinon un texte par défaut
  String get _nomComplet => _profil?.nomComplet ?? tr(context, 'utilisateur_defaut');

  @override
  Widget build(BuildContext context) {
    final email = _auth.email;
    final estSombre = context.estSombre;
    return Scaffold(
      backgroundColor: estSombre ? Couleurs.fondSombre : Couleurs.fondClair,
      appBar: barreTitre('ChronoDex'),
      
      body: Align(
        alignment: Alignment.topCenter,
        child:ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child:SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // Avatar & Email
            const CircleAvatar(
              radius: 45,
              backgroundColor: Couleurs.indigo,
              child: Icon(Icons.person, size: 50, color: Colors.white),
            ),
            const SizedBox(height: 12),
            
             _chargement
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    _nomComplet,
                    style:  TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: estSombre ? Colors.white : Colors.black87,
                    ),
                  ),

            const SizedBox(height: 4),
            Text(
              email,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),

            // Section : Mon Compte
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                tr(context,'mon_compte'),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,   ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: estSombre ? Couleurs.carteSombre : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline, color: Couleurs.indigo),
                    title: Text(tr(context,'infos_perso')),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () async {
                      // Action Informations Personnelles
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>  InfosPersoPage(),
                        ),
                      );
                      _chargerProfil();
                      // Action Préférences d'Affichage
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.settings_outlined, color: Couleurs.indigo),
                    title: Text(tr(context,'preferences')),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () {
                      Navigator.push(
                        context, 
                        MaterialPageRoute(
                          builder: (context)=> const PreferencesPage(),
                          ),
                          );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
      ),
      ),
    );
  }
}