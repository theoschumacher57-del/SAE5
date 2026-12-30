import 'package:flutter_test/flutter_test.dart';
import 'package:sae5/modeles/detection.dart';
import 'package:sae5/modeles/marque.dart';
import 'package:sae5/modeles/profil.dart';
import 'package:sae5/modeles/scan.dart';

void main() {
  group('Profil', () {
    test('fromMap lit toutes les colonnes', () {
      final profil = Profil.fromMap({
        'username': 'theo57',
        'name': 'Dupont',
        'firstname': 'Marie',
        'birthdate': '2004-03-05',
      });

      expect(profil.username, 'theo57');
      expect(profil.nom, 'Dupont');
      expect(profil.prenom, 'Marie');
      expect(profil.dateNaissance, DateTime(2004, 3, 5));
    });

    test('fromMap remplace les colonnes vides par des textes vides', () {
      final profil = Profil.fromMap({});

      expect(profil.username, '');
      expect(profil.nom, '');
      expect(profil.prenom, '');
      expect(profil.dateNaissance, isNull);
    });

    test('toMap renvoie les noms de colonnes de Supabase', () {
      final profil = Profil(
        username: 'theo57',
        nom: 'Dupont',
        prenom: 'Marie',
        dateNaissance: DateTime(2004, 3, 5),
      );

      expect(profil.toMap(), {
        'username': 'theo57',
        'name': 'Dupont',
        'firstname': 'Marie',
        'birthdate': '2004-03-05',
      });
    });

    test('toMap met null si la date de naissance est vide', () {
      expect(const Profil().toMap()['birthdate'], isNull);
    });

    group('nomComplet', () {
      test('donne "Prénom Nom" quand les deux existent', () {
        expect(const Profil(prenom: 'Marie', nom: 'Dupont').nomComplet, 'Marie Dupont');
      });

      test('marche avec seulement le prénom', () {
        expect(const Profil(prenom: 'Marie').nomComplet, 'Marie');
      });

      test('prend le username si le prénom et le nom sont vides', () {
        expect(const Profil(username: 'theo57').nomComplet, 'theo57');
      });

      test('renvoie null si tout est vide', () {
        expect(const Profil().nomComplet, isNull);
      });

      test('ignore un username composé seulement d\'espaces', () {
        expect(const Profil(username: '   ').nomComplet, isNull);
      });
    });
  });

  group('Marque', () {
    test('fromMap lit toutes les colonnes', () {
      final marque = Marque.fromMap({
        'id': 1,
        'nom': 'Seiko',
        'prix_min': 250,
        'prix_max': 2000,
        'annee_creation': 1881,
        'pays': 'Japon',
      });

      expect(marque.id, 1);
      expect(marque.nom, 'Seiko');
      expect(marque.prixMin, 250);
      expect(marque.prixMax, 2000);
      expect(marque.anneeCreation, 1881);
      expect(marque.pays, 'Japon');
    });

    test('fromMap accepte les colonnes facultatives vides', () {
      final marque = Marque.fromMap({'id': 2, 'nom': 'Pulsar'});

      expect(marque.prixMin, isNull);
      expect(marque.prixMax, isNull);
      expect(marque.anneeCreation, isNull);
      expect(marque.pays, isNull);
    });
  });

  group('Scan', () {
    test('fromMap lit un scan complet avec sa marque', () {
      final scan = Scan.fromMap({
        'id': 10,
        'score': 0.87,
        'score_marque': 0.92,
        'image_url': 'https://exemple.com/scans/photo.jpg',
        'scanned_at': '2026-12-23T14:30:00Z',
        'marques': {'id': 1, 'nom': 'Seiko'},
      });

      expect(scan.id, 10);
      expect(scan.score, 0.87);
      expect(scan.scoreMarque, 0.92);
      expect(scan.imageUrl, 'https://exemple.com/scans/photo.jpg');
      expect(scan.date, DateTime.utc(2026, 12, 23, 14, 30).toLocal());
      expect(scan.marque?.nom, 'Seiko');
    });

    test('fromMap transforme un score entier en double', () {
      final scan = Scan.fromMap({'id': 11, 'score': 1});

      expect(scan.score, 1.0);
      expect(scan.score, isA<double>());
    });

    test('fromMap accepte un scan sans marque, sans score et sans date', () {
      final scan = Scan.fromMap({'id': 12});

      expect(scan.score, isNull);
      expect(scan.scoreMarque, isNull);
      expect(scan.imageUrl, isNull);
      expect(scan.date, isNull);
      expect(scan.marque, isNull);
    });
  });

  group('MarqueIA', () {
    test('une marque avec un nom est reconnue', () {
      expect(const MarqueIA(classe: 'seiko', nom: 'Seiko').estReconnue, isTrue);
    });

    test('"autre" n\'est pas une marque reconnue', () {
      expect(const MarqueIA(classe: 'autre').estReconnue, isFalse);
    });

    test('la liste suit l\'ordre de sortie du classifieur', () {
      expect(marquesIA.map((m) => m.classe).toList(), ['seiko', 'tommy_hilfiger', 'autre']);
    });
  });

  group('ResultatAnalyse', () {
    test('regroupe la détection et la prédiction', () {
      final detection = Detection(x: 10, y: 20, width: 30, height: 40, confidence: 0.9);
      final prediction = PredictionMarque(marque: marquesIA.first, confidence: 0.8);

      final resultat = ResultatAnalyse(
        detection: detection,
        prediction: prediction,
        imageWidth: 640,
        imageHeight: 480,
        scale: 0.5,
        padX: 0,
        padY: 80,
        formatSortie: [1, 5, 8400],
      );

      expect(resultat.detection?.confidence, 0.9);
      expect(resultat.prediction?.marque.nom, 'Seiko');
      expect(resultat.imageWidth, 640);
      expect(resultat.formatSortie, [1, 5, 8400]);
    });
  });
}