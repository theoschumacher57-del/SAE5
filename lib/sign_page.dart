import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';
import 'theme_controller.dart';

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
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {'username': username,
        'name' : name,
        'firstname' : firstname,
        'birthdate' : _formatDateBdd(_birthdate!),},
      );

      if (mounted) {
        if (response.user != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Inscription réussie !'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
          );
        }
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message), backgroundColor: Colors.red),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur inattendue : $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Ouvre un calendrier pour choisir la date de naissance
  Future<void> _choisirDateNaissance() async {
    final aujourdhui = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _birthdate ?? DateTime(aujourdhui.year - 20),
      firstDate: DateTime(1900),
      lastDate: aujourdhui, // pas de date dans le futur
      helpText: 'Date de naissance',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (date != null) {
      setState(() {
        _birthdate = date;
        _birthdateError = null;
      });
    }
  }

  // Format pour la base de données : "2004-03-15"
  String _formatDateBdd(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // Format pour l'affichage : "15/03/2004"
  String _formatDateAffichage(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  InputDecoration _buildInputDecoration({String? hintText, String? errorText}) {
    return InputDecoration(
      hintText: hintText,
      errorText:
          errorText, // Affiche automatiquement le texte d'erreur et met la bordure en rouge
      border: const OutlineInputBorder(),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: errorText != null ? Colors.red : Colors.grey,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: errorText != null ? Colors.red : const Color(0xFF6C63FF),
          width: 2,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: themeClair,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3748)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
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
                    color: Color(0xFF2D3748),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 50),

                // 2. BLOC DU FORMULAIRE
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Adresse e-mail',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    SizedBox(height: 6),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _buildInputDecoration(
                        hintText: 'exemple@mail.com',
                        errorText: _emailError,
                      ),
                    ),
                    SizedBox(height: 16),

                    Text(
                      'Identifiant',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    SizedBox(height: 6),
                    TextField(
                      controller: _usernameController,
                      decoration: _buildInputDecoration(
                        hintText: 'Nom d\'utilisateur',
                        errorText: _usernameError,
                      ),
                    ),
                    SizedBox(height: 16),

                    Text(
                      'Nom',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    SizedBox(height: 6),
                    TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: _buildInputDecoration(
                        hintText: 'Dupont',
                        errorText: _nameError,
                      ),
                    ),
                    SizedBox(height: 16),

                    Text(
                      'Prénom',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    SizedBox(height: 6),
                    TextField(
                      controller: _firstnameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: _buildInputDecoration(
                        hintText: 'Marie',
                        errorText: _firstnameError,
                      ),
                    ),
                    SizedBox(height: 16),

                    Text(
                      'Date de naissance',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    SizedBox(height: 6),
                    // Champ cliquable : un clic ouvre le calendrier
                    InkWell(
                      onTap: _choisirDateNaissance,
                      child: InputDecorator(
                        decoration: _buildInputDecoration(
                          errorText: _birthdateError,
                        ).copyWith(
                          suffixIcon: const Icon(Icons.calendar_today, size: 20),
                        ),
                        child: Text(
                          _birthdate == null
                              ? 'JJ/MM/AAAA'
                              : _formatDateAffichage(_birthdate!),
                          style: TextStyle(
                            fontSize: 16,
                            color: _birthdate == null
                                ? Colors.grey[600]
                                : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),

                    Text(
                      'Mot de passe (8 caractères minimum)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    SizedBox(height: 6),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: _buildInputDecoration(
                        errorText: _passwordError,
                      ),
                    ),
                    SizedBox(height: 16),

                    Text(
                      'Confirmer le mot de passe',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    SizedBox(height: 6),
                    TextField(
                      controller: _confirmPasswordController,
                      obscureText: true,
                      decoration: _buildInputDecoration(
                        errorText: _confirmPasswordError,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // 3. BLOC DU BOUTON
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _signUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C63FF),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),

                        child: const Text(
                          'Soumettre',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),

                const SizedBox(height: 16),
                const Text(
                  'Vous avez déjà un compte ?',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    );
                  },
                  child: const Text(
                    'Se connecter',
                    style: TextStyle(
                      color: Color(0xFF6C63FF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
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
