import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'infos_perso_page.dart';
import 'preferences_page.dart';
import 'traductions.dart';


const String tableProfils = 'profiles';
 
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
 
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}
 
class _ProfilePageState extends State<ProfilePage> {
  final _supabase = Supabase.instance.client;
 
  bool _chargement = true;
  Map<String, dynamic>? _profil; // la ligne de la table pour cet utilisateur
 
  @override
  void initState() {
    super.initState();
    _chargerProfil();
  }
 
  // Lit la ligne de l'utilisateur connecté dans la table
  Future<void> _chargerProfil() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      _chargement = false;
      return;
    }
    try {
      final data = await _supabase
          .from(tableProfils)
          .select()
          .eq('user_id', user.id)
          .maybeSingle();
      if (!mounted) return;
      setState(() {
        _profil = data;
        _chargement = false;
      });
    } catch (e) {
      debugPrint('Erreur chargement profil : $e');
      if (!mounted) return;
      setState(() => _chargement = false);
    }
  }
 
  // "Prénom Nom", sinon le username, sinon un texte par défaut
  String get _nomComplet {
    final prenom = (_profil?['firstname'] ?? '').toString().trim();
    final nom = (_profil?['name'] ?? '').toString().trim();
    final complet = '$prenom $nom'.trim();
    if (complet.isNotEmpty) return complet;
    final username = (_profil?['username'] ?? '').toString().trim();
    if (username.isNotEmpty) return username;
    return tr(context, 'utilisateur_defaut');
  }

  @override
  Widget build(BuildContext context) {
    final email = _supabase.auth.currentUser?.email ?? '';
    final estSombre = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: estSombre ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text('ChronoDex', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        
      ),
      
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
              backgroundColor: Color(0xFF6366F1),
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
                color: estSombre ?  const Color(0xFF1E293B) :  Colors.white,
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
                    leading: const Icon(Icons.person_outline, color: Color(0xFF6366F1)),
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
                    leading: const Icon(Icons.settings_outlined, color: Color(0xFF6366F1)),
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