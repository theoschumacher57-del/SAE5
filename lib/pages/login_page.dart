import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'sign_page.dart';
import '../app/theme_controller.dart';
import 'navigation_page.dart';
import '../app/couleurs.dart';
import '../outils/outils.dart';
import '../widgets/champ_formulaire.dart';
import '../widgets/barres.dart';
import '../widgets/bouton_principal.dart';
import '../services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Contrôleurs pour récupérer l'e-mail et le mot de passe
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = AuthService();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // Vérifications de base
    if (email.isEmpty || password.isEmpty) {
      context.afficherMessage('Veuillez remplir tous les champs');    
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Connexion avec Supabase Auth
      await _auth.connexion(email, password);

      if (mounted) {
        context.afficherSucces('Connexion réussie ! Bienvenue sur ChronoDex 🎉');
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const NavigationPage()),
          (route) => false,
        );
      }
    } on AuthException catch(e) {
      debugPrint('Erreur de connexion : $e');
      if (mounted) {
        context.afficherErreur('Informations de connexion incorrectes !');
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
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  // De retour ?
                  const Align(
                    alignment: Alignment.center,
                    child: Text(
                      'De retour ?',
                      style: TextStyle(fontSize: 16, color: Color(0xFF718096)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Connexion
                  const Align(
                    alignment: Alignment.center,
                    child: Text(
                      'Connexion',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Couleurs.texteFonce,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Champ Adresse Mail
                  ChampFormulaire(
                    label: 'Adresse Mail',
                    controller: _emailController,
                    hintText: 'exemple@gmail.com',
                    keyboardType: TextInputType.emailAddress,
                  ),

                  // Champ Mot de passe
                  ChampFormulaire(
                    label: 'Mot de passe (8 caractères minimum)',
                    controller: _passwordController,
                    obscureText: true,
                  ),

                  // Bouton Soumettre
                  BoutonPrincipal(
                    texte: 'Soumettre',
                    onPressed: _signIn,
                    chargement: _isLoading,
                  ),
                  const SizedBox(height: 20),

                  //Bloc vous n'avez pas encore de compte ?
                  Align(
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        const Text(
                          "Vous n'avez pas encore de compte ?",
                          style: TextStyle(color: Color(0xFF718096)),
                        ),
                        TextButton(
                          onPressed: () {
                            // Action pour aller vers la page d'inscription si besoin
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignPage(),
                              ),
                            );
                          },
                          child: const Text(
                            'Inscription',
                            style: TextStyle(
                              color: Couleurs.violet,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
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
      ),
      ),
    );
  }
}