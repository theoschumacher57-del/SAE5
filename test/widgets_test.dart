import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sae5/app/couleurs.dart';
import 'package:sae5/modeles/detection.dart';
import 'package:sae5/widgets/barres.dart';
import 'package:sae5/widgets/bouton_principal.dart';
import 'package:sae5/widgets/champ_formulaire.dart';
import 'package:sae5/widgets/peintre_detection.dart';

// Affiche un widget dans une page, avec le thème choisi
Widget page(Widget enfant, {ThemeData? theme}) {
  return MaterialApp(theme: theme, home: Scaffold(body: enfant));
}

void main() {
  group('EtiquetteChamp', () {
    testWidgets('affiche le texte en gris en mode clair', (tester) async {
      await tester.pumpWidget(page(const EtiquetteChamp('Nom'), theme: ThemeData.light()));

      final texte = tester.widget<Text>(find.text('Nom'));
      expect(texte.style?.color, Colors.black54);
    });

    testWidgets('affiche le texte en blanc en mode sombre', (tester) async {
      await tester.pumpWidget(page(const EtiquetteChamp('Nom'), theme: ThemeData.dark()));

      final texte = tester.widget<Text>(find.text('Nom'));
      expect(texte.style?.color, Colors.white70);
    });
  });

  group('ChampFormulaire', () {
    testWidgets('affiche le label et remplit le controller', (tester) async {
      final controleur = TextEditingController();
      await tester.pumpWidget(page(ChampFormulaire(label: 'Nom', controller: controleur, hintText: 'Dupont')));

      await tester.enterText(find.byType(TextField), 'Martin');

      expect(find.text('Nom'), findsOneWidget);
      expect(find.text('Dupont'), findsOneWidget);
      expect(controleur.text, 'Martin');
    });

    testWidgets('transmet les options au TextField', (tester) async {
      await tester.pumpWidget(page(ChampFormulaire(
        label: 'Mot de passe',
        controller: TextEditingController(),
        obscureText: true,
        enabled: false,
      )));

      final champ = tester.widget<TextField>(find.byType(TextField));
      expect(champ.obscureText, isTrue);
      expect(champ.enabled, isFalse);
    });

    testWidgets('style normal : fond blanc et indigo au clic', (tester) async {
      await tester.pumpWidget(page(
        ChampFormulaire(label: 'Nom', controller: TextEditingController()),
        theme: ThemeData.light(),
      ));

      final decoration = tester.widget<TextField>(find.byType(TextField)).decoration!;
      expect(decoration.fillColor, Colors.white);
      expect((decoration.focusedBorder as OutlineInputBorder).borderSide.color, Couleurs.indigo);
    });

    testWidgets('avec une erreur : message et bordures rouges', (tester) async {
      await tester.pumpWidget(page(
        ChampFormulaire(label: 'Nom', controller: TextEditingController(), errorText: 'Champ obligatoire'),
      ));

      final decoration = tester.widget<TextField>(find.byType(TextField)).decoration!;
      expect(find.text('Champ obligatoire'), findsOneWidget);
      expect((decoration.enabledBorder as OutlineInputBorder).borderSide.color, Colors.red);
      expect((decoration.focusedBorder as OutlineInputBorder).borderSide.color, Colors.red);
    });

    testWidgets('mode sombre : fond sombre', (tester) async {
      await tester.pumpWidget(page(
        ChampFormulaire(label: 'Nom', controller: TextEditingController()),
        theme: ThemeData.dark(),
      ));

      final decoration = tester.widget<TextField>(find.byType(TextField)).decoration!;
      expect(decoration.fillColor, Couleurs.carteSombre);
    });
  });

  group('ChampDate', () {
    testWidgets('affiche la date choisie au format JJ/MM/AAAA', (tester) async {
      await tester.pumpWidget(page(ChampDate(
        label: 'Date de naissance',
        date: DateTime(2004, 3, 5),
        onChanged: (_) {},
      )));

      expect(find.text('Date de naissance'), findsOneWidget);
      expect(find.text('05/03/2004'), findsOneWidget);
    });

    testWidgets('en mode sombre, la date est écrite en blanc', (tester) async {
      await tester.pumpWidget(page(
        ChampDate(label: 'Date', date: DateTime(2004, 3, 5), onChanged: (_) {}),
        theme: ThemeData.dark(),
      ));

      expect(tester.widget<Text>(find.text('05/03/2004')).style?.color, Colors.white);
    });

    testWidgets('valider le calendrier renvoie la date à la page', (tester) async {
      DateTime? choisie;
      await tester.pumpWidget(page(ChampDate(
        label: 'Date',
        date: DateTime(2004, 3, 5),
        onChanged: (date) => choisie = date,
      )));

      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);

      await tester.tap(find.byType(TextButton).last);
      await tester.pumpAndSettle();

      expect(choisie, DateTime(2004, 3, 5));
    });

    testWidgets('sans date, le calendrier s\'ouvre 20 ans en arrière', (tester) async {
      DateTime? choisie;
      await tester.pumpWidget(page(ChampDate(
        label: 'Date',
        date: null,
        onChanged: (date) => choisie = date,
      )));

      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextButton).last);
      await tester.pumpAndSettle();

      expect(choisie?.year, DateTime.now().year - 20);
    });

    testWidgets('annuler le calendrier ne change rien', (tester) async {
      var appels = 0;
      await tester.pumpWidget(page(ChampDate(
        label: 'Date',
        date: DateTime(2004, 3, 5),
        errorText: 'Date obligatoire',
        onChanged: (_) => appels++,
      )));

      expect(find.text('Date obligatoire'), findsOneWidget);

      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextButton).first);
      await tester.pumpAndSettle();

      expect(appels, 0);
    });
  });

  group('BoutonPrincipal', () {
    testWidgets('un clic appelle onPressed', (tester) async {
      var clics = 0;
      await tester.pumpWidget(page(BoutonPrincipal(texte: 'Valider', onPressed: () => clics++)));

      await tester.tap(find.text('Valider'));

      expect(clics, 1);
    });

    testWidgets('en chargement : rond qui tourne et bouton désactivé', (tester) async {
      await tester.pumpWidget(page(BoutonPrincipal(texte: 'Valider', onPressed: () {}, chargement: true)));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Valider'), findsNothing);
      expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed, isNull);
    });

    testWidgets('sans onPressed, le bouton est désactivé', (tester) async {
      await tester.pumpWidget(page(const BoutonPrincipal(texte: 'Valider', onPressed: null)));

      expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed, isNull);
    });
  });

  group('Barres', () {
    testWidgets('barreTitre affiche le titre', (tester) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(appBar: barreTitre('Profil'))));

      expect(find.text('Profil'), findsOneWidget);
    });

    testWidgets('barreRetour revient à la page précédente', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => Scaffold(appBar: barreRetour(context), body: const Text('Page 2')),
              ),
            ),
            child: const Text('Ouvrir'),
          ),
        ),
      ));

      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      expect(find.text('Page 2'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Page 2'), findsNothing);
    });
  });

  group('PeintreDetection', () {
    final detection = Detection(x: 160, y: 160, width: 100, height: 80, confidence: 0.9);

    ResultatAnalyse resultat({Detection? avec}) => ResultatAnalyse(
          detection: avec,
          prediction: null,
          imageWidth: 640,
          imageHeight: 480,
          scale: 0.5,
          padX: 0,
          padY: 80,
          formatSortie: [1, 5, 8400],
        );

    Future<void> dessiner(WidgetTester tester, PeintreDetection peintre) {
      return tester.pumpWidget(MaterialApp(home: CustomPaint(painter: peintre)));
    }

    testWidgets('ne dessine rien sans résultat', (tester) async {
      await dessiner(tester, const PeintreDetection(resultat: null));
      expect(tester.takeException(), isNull);
    });

    testWidgets('ne dessine rien si aucune montre n\'est détectée', (tester) async {
      await dessiner(tester, PeintreDetection(resultat: resultat()));
      expect(tester.takeException(), isNull);
    });

    testWidgets('dessine le cadre sans étiquette', (tester) async {
      await dessiner(tester, PeintreDetection(resultat: resultat(avec: detection)));
      expect(tester.takeException(), isNull);
    });

    testWidgets('dessine le cadre et l\'étiquette', (tester) async {
      await dessiner(tester, PeintreDetection(resultat: resultat(avec: detection), etiquette: 'Seiko 87%'));
      expect(tester.takeException(), isNull);
    });

    test('shouldRepaint : faux si rien n\'a changé', () {
      final r = resultat(avec: detection);
      final peintre = PeintreDetection(resultat: r, etiquette: 'Seiko');

      expect(peintre.shouldRepaint(PeintreDetection(resultat: r, etiquette: 'Seiko')), isFalse);
    });

    test('shouldRepaint : vrai si l\'étiquette change', () {
      final r = resultat(avec: detection);
      final peintre = PeintreDetection(resultat: r, etiquette: 'Seiko');

      expect(peintre.shouldRepaint(PeintreDetection(resultat: r, etiquette: 'Tommy')), isTrue);
    });
  });
}