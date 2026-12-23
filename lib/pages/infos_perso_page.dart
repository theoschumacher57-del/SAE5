import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../app/traductions.dart';
import '../app/couleurs.dart';
import '../outils/outils.dart';
import '../widgets/champ_formulaire.dart';
import '../widgets/barres.dart';
import '../modeles/Profil.dart';
import '../services/auth_service.dart';
import '../services/profil_service.dart';

class InfosPersoPage extends StatefulWidget {
  const InfosPersoPage({super.key});

  @override
  State<InfosPersoPage> createState() => _InfosPersoPageState();
}

class _InfosPersoPageState extends State<InfosPersoPage> {
  final _profilService = ProfilService();

  final _usernameController = TextEditingController();
  final _nameController = TextEditingController();
  final _firstnameController = TextEditingController();
  final _nouveauMdpController = TextEditingController();
  final _confirmationMdpController = TextEditingController();
  final _emailController = TextEditingController();
  final _auth = AuthService();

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
    _emailController.dispose();
    super.dispose();
  }

  // 1. Pré-remplir le formulaire avec les infos actuelles
  Future<void> _chargerInfos() async {
    _emailController.text = _auth.email;
    try {
      final profil = await _profilService.charger();
      if (profil != null) {
        _usernameController.text = profil.username;
        _nameController.text = profil.nom;
        _firstnameController.text = profil.prenom;
        _birthdate = profil.dateNaissance;
      }
    } catch (e) {
      if (!mounted) return;
      context.afficherErreur('${tr(context, 'erreur_chargement')} : $e');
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

    setState(() => _enregistrement = true);
    try {
      final enregistre = await _profilService.enregistrer(Profil(
        username: username,
        nom: name,
        prenom: firstname,
        dateNaissance: _birthdate,
      ));
      if (!mounted) return;

      if (!enregistre) {
        context.afficherMessage(tr(context, 'profil_introuvable'), couleur: Colors.orange);
        return;
      }

      context.afficherSucces(tr(context, 'infos_enregistrees'));
      if (mounted) Navigator.pop(context); // retour à la page profil
    } catch (e) {
      if (!mounted) return;
      context.afficherErreur('${tr(context, 'erreur_enregistrement')} : $e');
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
      await _auth.changerMotDePasse(nouveau);

      if (!mounted) return;
      _nouveauMdpController.clear();
      _confirmationMdpController.clear();
      context.afficherSucces(tr(context, 'mdp_change'));
    } on AuthException catch (e) {
      if (!mounted) return;
      context.afficherErreur('${tr(context, 'erreur_mdp')} : ${e.message}');
    } catch (e) {
      if (!mounted) return;
      context.afficherErreur('${tr(context, 'erreur_mdp')} : $e');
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



  @override
  Widget build(BuildContext context) {
    final estSombre = context.estSombre;

    return Scaffold(
      backgroundColor: estSombre ? Couleurs.fondSombre : Couleurs.fondClair,
      appBar: barreTitre(tr(context, 'infos_perso')),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   // E-mail : affiché mais non modifiable
                  ChampFormulaire(
                    label: tr(context, 'adresse_email'),
                    controller: _emailController,
                    enabled: false,
                  ),
                  ChampFormulaire(
                    label: tr(context, 'identifiant'),
                    controller: _usernameController,
                    errorText: _usernameError,
                  ),
                  ChampFormulaire(
                    label: tr(context, 'nom'),
                    controller: _nameController,
                    hintText: 'Dupont',
                    errorText: _nameError,
                    textCapitalization: TextCapitalization.words,
                  ),
                  ChampFormulaire(
                    label: tr(context, 'prenom'),
                    controller: _firstnameController,
                    hintText: 'Marie',
                    errorText: _firstnameError,
                    textCapitalization: TextCapitalization.words,
                  ),

                  EtiquetteChamp(tr(context, 'date_naissance')),
                  InkWell(
                    onTap: _choisirDateNaissance,
                    borderRadius: BorderRadius.circular(10),
                    child: InputDecorator(
                      decoration: decorationChamp(context).copyWith(
                        suffixIcon: const Icon(Icons.calendar_today, size: 20),
                      ),
                      child: Text(
                        _birthdate == null ? tr(context, 'format_date') : _birthdate!.formatAffichage,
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
                        backgroundColor: Couleurs.indigo,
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

                                    ChampFormulaire(
                    label: tr(context, 'nouveau_mdp'),
                    controller: _nouveauMdpController,
                    errorText: _nouveauMdpError,
                    obscureText: true,
                  ),
                  ChampFormulaire(
                    label: tr(context, 'confirmer_mdp'),
                    controller: _confirmationMdpController,
                    errorText: _confirmationMdpError,
                    obscureText: true,
                  ),
                  const SizedBox(height: 8),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: _changementMdp ? null : _changerMotDePasse, 
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Couleurs.indigo,
                        side: const BorderSide(color: Couleurs.indigo, width: 1.5),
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