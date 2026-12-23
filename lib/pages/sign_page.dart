import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';
import '../app/theme_controller.dart';
import '../app/couleurs.dart';
import '../outils/outils.dart';
import '../widgets/champ_formulaire.dart';
import '../widgets/barres.dart';
import '../widgets/bouton_principal.dart';
import '../services/auth_service.dart';
import '../modeles/Profil.dart';

class SignPage extends StatefulWidget {
  const SignPage({super.key});

  @override
  State<SignPage> createState() => _SignPageState();
}

class _SignPageState extends State<SignPage> {
  // Permet de récupérer la valeur des champs
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _nameController = TextEditingController();
  final _firstnameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _auth = AuthService();

  DateTime? _birthdate;
  bool _isLoading = false;

  String? _emailError;
  String? _usernameError;
  String? _nameError;
  String? _firstnameError;
  String? _birthdateError;
  String? _passwordError;
  String? _confirmPasswordError;

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _nameController.dispose();
    _firstnameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    final email = _emailController.text.trim();
    final username = _usernameController.text.trim();
    final name = _nameController.text.trim();
    final firstname = _firstnameController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    setState(() {
      _emailError = null;
      _usernameError = null;
      _nameError = null;
      _firstnameError = null;
      _birthdateError = null;
      _passwordError = null;
      _confirmPasswordError = null;
    });

    bool hasError = false;

    // Vérifications individuelles pour cibler le champ en erreur
    if (email.isEmpty) {
      setState(() => _emailError = 'Veuillez remplir ce champ');
      hasError = true;
    } else if (!emailRegExp.hasMatch(email)) {
      setState(() => _emailError = 'Format d\'e-mail invalide');
      hasError = true;
    }
    if (username.isEmpty) {
      setState(() => _usernameError = 'Veuillez remplir ce champ');
      hasError = true;
    }
    if (name.isEmpty) {
      setState(() => _nameError = 'Veuillez remplir ce champ');
      hasError = true;
    }
    if (firstname.isEmpty) {
      setState(() => _firstnameError = 'Veuillez remplir ce champ');
      hasError = true;
    }
    if (_birthdate == null) {
      setState(() => _birthdateError = 'Veuillez choisir votre date de naissance');
      hasError = true;
    }
    if (password.isEmpty) {
      setState(() => _passwordError = 'Veuillez remplir ce champ');
      hasError = true;
    } else if (password.length < 8) {
      setState(
        () =>
            _passwordError = 'Le mot de passe doit faire au moins 8 caractères',
      );
      hasError = true;
    }
    if (confirmPassword.isEmpty) {
      setState(
        () => _confirmPasswordError = 'Veuillez confirmer le mot de passe',
      );
      hasError = true;
    } else if (password != confirmPassword) {
      setState(
        () => _confirmPasswordError = 'Les mots de passe ne correspondent pas',
      );
      hasError = true;
    }

    if (hasError) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final inscrit = await _auth.inscription(
        email: email,
        motDePasse: password,
        profil: Profil(
          username: username,
          nom: name,
          prenom: firstname,
          dateNaissance: _birthdate,
        ),
      );

      if (mounted) {
        if (inscrit) {
          context.afficherSucces('Inscription réussie !');
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
          );
        }
      }
    } on AuthException catch (error) {
      if (mounted) {
        context.afficherErreur(error.message);
      }
    } catch (error) {
      if (mounted) {
        context.afficherErreur('Erreur inattendue : $error');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: themeClair,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: barreRetour(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),

                // 1. TITRE / EN-TÊTE
                const Text(
                  'Bienvenue !',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF757575),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Créer un compte',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    color: Couleurs.texteFonce,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 50),



                 // 2. BLOC DU FORMULAIRE
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ChampFormulaire(
                      label: 'Adresse e-mail',
                      controller: _emailController,
                      hintText: 'exemple@mail.com',
                      errorText: _emailError,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    ChampFormulaire(
                      label: 'Identifiant',
                      controller: _usernameController,
                      hintText: 'Nom d\'utilisateur',
                      errorText: _usernameError,
                    ),
                    ChampFormulaire(
                      label: 'Nom',
                      controller: _nameController,
                      hintText: 'Dupont',
                      errorText: _nameError,
                      textCapitalization: TextCapitalization.words,
                    ),
                    ChampFormulaire(
                      label: 'Prénom',
                      controller: _firstnameController,
                      hintText: 'Marie',
                      errorText: _firstnameError,
                      textCapitalization: TextCapitalization.words,
                    ),

                    // Date de naissance : champ spécial qui ouvre le calendrier
                    ChampDate(
                      label: 'Date de naissance',
                      date: _birthdate,
                      errorText: _birthdateError,
                      onChanged: (date) => setState(() {
                        _birthdate = date;
                        _birthdateError = null;
                      }),
                    ),

                    ChampFormulaire(
                      label: 'Mot de passe (8 caractères minimum)',
                      controller: _passwordController,
                      errorText: _passwordError,
                      obscureText: true,
                    ),
                    ChampFormulaire(
                      label: 'Confirmer le mot de passe',
                      controller: _confirmPasswordController,
                      errorText: _confirmPasswordError,
                      obscureText: true,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 3. BLOC DU BOUTON
                  BoutonPrincipal(
                  texte: 'Soumettre',
                  onPressed: _signUp,
                  chargement: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
