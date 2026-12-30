import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sae5/app/langue_controller.dart';
import 'package:sae5/app/theme_controller.dart';
import 'package:sae5/app/traductions.dart';

void main() {
  test('l\'appli démarre en mode clair et en français', () {
    expect(modeTheme.value, ThemeMode.light);
    expect(langue.value.languageCode, 'fr');
    expect(themeClair.brightness, Brightness.light);
  });

  testWidgets('tr traduit une clé connue', (tester) async {
    late String texte;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            texte = tr(context, 'langue');
            return const SizedBox();
          },
        ),
      ),
    );

    expect(texte, 'Language');
  });

  testWidgets('tr renvoie la clé elle-même si elle est inconnue', (tester) async {
    late String texte;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            texte = tr(context, 'cle_qui_existe_pas');
            return const SizedBox();
          },
        ),
      ),
    );

    expect(texte, 'cle_qui_existe_pas');
  });
}