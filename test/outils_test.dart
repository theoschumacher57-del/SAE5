import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sae5/outils/outils.dart';

// Affiche une page vide et renvoie son context, pour tester les extensions
Future<BuildContext> monterPage(WidgetTester tester, {ThemeData? theme}) async {
  late BuildContext contexte;
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            contexte = context;
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  return contexte;
}

void main() {
  group('OutilsDate', () {
    test('formatBdd donne AAAA-MM-JJ avec des zéros', () {
      final date = DateTime(2004, 3, 5);

      final resultat = date.formatBdd;

      expect(resultat, '2004-03-05');
    });

    test('formatAffichage donne JJ/MM/AAAA', () {
      expect(DateTime(2004, 3, 5).formatAffichage, '05/03/2004');
    });

    test('formatAffichageHeure ajoute les heures et les minutes', () {
      expect(DateTime(2026, 12, 23, 9, 7).formatAffichageHeure, '23/12/2026 09:07');
    });
  });

  group('OutilsContext', () {
    testWidgets('estSombre est faux avec le thème clair', (tester) async {
      final context = await monterPage(tester, theme: ThemeData.light());

      expect(context.estSombre, isFalse);
    });

    testWidgets('estSombre est vrai avec le thème sombre', (tester) async {
      final context = await monterPage(tester, theme: ThemeData.dark());

      expect(context.estSombre, isTrue);
    });

    testWidgets('afficherSucces affiche un message vert', (tester) async {
      final context = await monterPage(tester);

      context.afficherSucces('Bravo');
      await tester.pump();

      expect(find.text('Bravo'), findsOneWidget);
      expect(tester.widget<SnackBar>(find.byType(SnackBar)).backgroundColor, Colors.green);
    });

    testWidgets('afficherErreur affiche un message rouge', (tester) async {
      final context = await monterPage(tester);

      context.afficherErreur('Oups');
      await tester.pump();

      expect(find.text('Oups'), findsOneWidget);
      expect(tester.widget<SnackBar>(find.byType(SnackBar)).backgroundColor, Colors.red);
    });

    testWidgets('afficherMessage sans couleur garde la couleur par défaut', (tester) async {
      final context = await monterPage(tester);

      context.afficherMessage('Info');
      await tester.pump();

      expect(find.text('Info'), findsOneWidget);
      expect(tester.widget<SnackBar>(find.byType(SnackBar)).backgroundColor, isNull);
    });

    testWidgets('afficherMessage ne fait rien si la page est fermée', (tester) async {
      final ancienContext = await monterPage(tester);
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Text('Autre page'))));

      ancienContext.afficherMessage('Fantôme');
      await tester.pump();

      expect(find.text('Fantôme'), findsNothing);
    });
  });
}