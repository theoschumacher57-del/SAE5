import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'profil_page.dart' show tableProfils;
import 'traductions.dart';

class InfosPersoPage extends StatefulWidget {
  const InfosPersoPage({super.key});

  @override
  State<InfosPersoPage> createState() => _InfosPersoPageState();
}

class _InfosPersoPageState extends State<InfosPersoPage> {
  final _supabase = Supabase.instance.client;

  final _usernameController = TextEditingController();
  final _nameController = TextEditingController();
  final _firstnameController = TextEditingController();
  final _nouveauMdpController = TextEditingController();
  final _confirmationMdpController = TextEditingController();
  DateTime? _birthdate;

  bool _chargement = true;
  bool _enregistrement = false;
  bool _changementMdp = false;

  String? _usernameError;
  String? _nameError;
  String? _firstnameError;
  String? _nouveauMdpError;
  String? _confirmationMdpError;

  @override
  void initState() {
    super.initState();
    _chargerInfos();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _nameController.dispose();
    _firstnameController.dispose();
    _nouveauMdpController.dispose();
    _confirmationMdpController.dispose();
    super.dispose();
  }

  // 1. Pré-remplir le formulaire avec les infos actuelles
  Future<void> _chargerInfos() async {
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
      if (data != null) {
        _usernameController.text = data['username'] ?? '';
        _nameController.text = data['name'] ?? '';
        _firstnameController.text = data['firstname'] ?? '';
        if (data['birthdate'] != null) {
          _birthdate = DateTime.tryParse(data['birthdate']);
        }
      }
    } catch (e) {
      if (!mounted) return;
      _afficherMessage('${tr(context, 'erreur_chargement')} : $e', Colors.red);
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  // 2. Enregistrer les modifications dans la table
  Future<void> _enregistrer() async {
    final username = _usernameController.text.trim();
    final name = _nameController.text.trim();
    final firstname = _firstnameController.text.trim();

    setState(() {
      _usernameError = username.isEmpty ? tr(context, 'champ_obligatoire') : null;
      _nameError = name.isEmpty ? tr(context, 'champ_obligatoire') : null;
      _firstnameError = firstname.isEmpty ? tr(context, 'champ_obligatoire') : null;
    });
    if (_usernameError != null || _nameError != null || _firstnameError != null) {
      return;
    }

    final user = _supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _enregistrement = true);
    try {
      final resultat = await _supabase.from(tableProfils).update({
        'username': username,
        'name': name,
        'firstname': firstname,
        'birthdate': _birthdate == null ? null : _formatDateBdd(_birthdate!),
        'updated': DateTime.now().toIso8601String(),
      }).eq('user_id', user.id).select();
      if (!mounted) return;

      if (resultat.isEmpty) {
        _afficherMessage(tr(context, 'profil_introuvable'), Colors.orange);
        return;
      }

      _afficherMessage(tr(context, 'infos_enregistrees'), Colors.green);
      if (mounted) Navigator.pop(context); // retour à la page profil
    } catch (e) {
      if (!mounted) return;
      _afficherMessage('${tr(context, 'erreur_enregistrement')} : $e', Colors.red);
    } finally {
      if (mounted) setState(() => _enregistrement = false);
    }
  }

  // 3. Changer le mot de passe
  Future<void> _changerMotDePasse() async {
    final nouveau = _nouveauMdpController.text;
    final confirmation = _confirmationMdpController.text;

    // Vérifications
    setState(() {
      if (nouveau.isEmpty) {
        _nouveauMdpError = tr(context, 'champ_obligatoire');
      } else if (nouveau.length < 8) {
        _nouveauMdpError = tr(context, 'mdp_trop_court');
      } else {
        _nouveauMdpError = null;
      }

      _confirmationMdpError =
          confirmation != nouveau ? tr(context, 'mdp_differents') : null;
    });
    if (_nouveauMdpError != null || _confirmationMdpError != null) {
      return;
    }

    // Envoi à Supabase
    setState(() => _changementMdp = true);
    try {
      await _supabase.auth.updateUser(UserAttributes(password: nouveau));

      if (!mounted) return;
      _nouveauMdpController.clear();
      _confirmationMdpController.clear();
      _afficherMessage(tr(context, 'mdp_change'), Colors.green);
    } on AuthException catch (e) {
      if (!mounted) return;
      _afficherMessage('${tr(context, 'erreur_mdp')} : ${e.message}', Colors.red);
    } catch (e) {
      if (!mounted) return;
      _afficherMessage('${tr(context, 'erreur_mdp')} : $e', Colors.red);
    } finally {
      if (mounted) setState(() => _changementMdp = false);
    }
  }

  Future<void> _choisirDateNaissance() async {
    final aujourdhui = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _birthdate ?? DateTime(aujourdhui.year - 20),
      firstDate: DateTime(1900),
      lastDate: aujourdhui,
      helpText: tr(context, 'date_naissance'),
      cancelText: tr(context, 'annuler'),
      confirmText: tr(context, 'valider'),
    );
    if (date != null) setState(() => _birthdate = date);
  }

  String _formatDateBdd(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _formatDateAffichage(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  void _afficherMessage(String message, Color couleur) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: couleur),
    );
  }

  InputDecoration _decoration({String? hintText, String? errorText}) {
    final estSombre = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      hintText: hintText,
      errorText: errorText,
      filled: true,
      fillColor: estSombre ? Color(0xFF1E293B) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: errorText != null ? Colors.red : Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: errorText != null ? Colors.red : const Color(0xFF6366F1),
          width: 2,
        ),
      ),
    );
  }

  Widget _label(String texte) {
    final estSombre = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        texte,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: estSombre ? Colors.white70 : Colors.black54,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = _supabase.auth.currentUser?.email ?? '';
    final estSombre = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: estSombre ? Color(0xFF0F172A) : Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text(
          tr(context, 'infos_perso'),
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // E-mail : affiché mais non modifiable
                  _label(tr(context, 'adresse_email')),
                  TextField(
                    enabled: false,
                    controller: TextEditingController(text: email),
                    decoration: _decoration(),
                  ),
                  const SizedBox(height: 16),

                  _label(tr(context, 'identifiant')),
                  TextField(
                    controller: _usernameController,
                    decoration: _decoration(errorText: _usernameError),
                  ),
                  const SizedBox(height: 16),

                  _label(tr(context, 'nom')),
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _decoration(hintText: 'Dupont', errorText: _nameError),
                  ),
                  const SizedBox(height: 16),

                  	_label(tr(context, 'prenom')),
                  TextField(
                    controller: _firstnameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _decoration(hintText: 'Marie', errorText: _firstnameError),
                  ),
                  const SizedBox(height: 16),

                  _label(tr(context, 'date_naissance')),
                  InkWell(
                    onTap: _choisirDateNaissance,
                    borderRadius: BorderRadius.circular(10),
                    child: InputDecorator(
                      decoration: _decoration().copyWith(
                        suffixIcon: const Icon(Icons.calendar_today, size: 20),
                      ),
                      child: Text(
                        _birthdate == null ? tr(context, 'format_date') : _formatDateAffichage(_birthdate!),
                        style: TextStyle(
                          fontSize: 16,
                          color: _birthdate == null ? Colors.grey[600] :(estSombre ? Colors.white : Colors.black87) ,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _enregistrement ? null : _enregistrer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _enregistrement
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              tr(context, 'enregistrer'),
                              style: TextStyle(fontSize: 16, color: Colors.white),
                            ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 16),

                  Text(
                    tr(context, 'changer_mdp'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: estSombre ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _label(tr(context, 'nouveau_mdp')),
                  TextField(
                    controller: _nouveauMdpController,
                    obscureText: true,
                    decoration: _decoration(errorText: _nouveauMdpError),
                  ),
                  const SizedBox(height: 16),

                  _label(tr(context, 'confirmer_mdp')),
                  TextField(
                    controller: _confirmationMdpController,
                    obscureText: true,
                    decoration: _decoration(errorText: _confirmationMdpError),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: _changementMdp ? null : _changerMotDePasse, 
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF6366F1),
                        side: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _changementMdp
                        ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : Text(
                          tr(context, 'changer_mdp'),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}