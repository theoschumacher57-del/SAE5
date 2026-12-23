import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';
import 'sign_page.dart';
import 'theme_controller.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'langue_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de Supabase avec l'URL et la clé publishable
  await Supabase.initialize(
    url: 'https://jcqzuogpwmfllutgggxh.supabase.co',
    publishableKey: 'sb_publishable_M1Ibd2F7ddJ5yjBo3TJ12A_9fm_Sun5', //
  );

  final prefs = await SharedPreferences.getInstance();

  final sombre = prefs.getBool('mode_sombre') ?? false;
  modeTheme.value = sombre ? ThemeMode.dark : ThemeMode.light;

  final codeLangue = prefs.getString('langue') ?? 'fr';
  langue.value = Locale(codeLangue);

  modeTheme.addListener((){
    prefs.setBool('mode_sombre', modeTheme.value == ThemeMode.dark);
  });

  langue.addListener((){
    prefs.setString('langue', langue.value.languageCode);
  });


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: modeTheme,
      builder: (context, mode, child){
        return ValueListenableBuilder<Locale>(
          valueListenable: langue,
          builder: (context,langueActuelle, child){
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: "ChronoDex",
          theme: themeClair,
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6C63FF),
              brightness: Brightness.dark,
              ),
          ),
          themeMode: mode,

          // --- Langue ---
            locale: langueActuelle,
            supportedLocales: const [
                Locale('fr'),
                Locale('en'),
              ],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
          home: const LandingPage(),
        );
      },
      );
  },
    );
  }
}

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: themeClair, 
      child: Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. BLOC EN-TÊTE
                  Column(
                    children: [
                      const SizedBox(height: 30),
                      const Text(
                        'Bienvenue sur ChronoDex !',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Scannez et identifiez vos montres en un instant',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF757575),
                        ),
                      ),
                    ],
                  ),
                  // BLOC AVEC L'IMAGE
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20.0),
                      child: Image.asset(
                        'assets/images/landing_illustration.jpg',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, StackTrace) {
                          return Icon(
                            Icons.watch_sharp,
                            size: 120,
                            color: Colors.grey[400],
                          );
                        },
                      ),
                    ),
                  ),
                  // BLOC AVEC BOUTON
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginPage(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C63FF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Connexion',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignPage(),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: Color(0xFF6C63FF),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Inscription',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6C63FF),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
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
