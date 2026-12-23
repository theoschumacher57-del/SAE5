import 'dart:math' as math;
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import '../modeles/detection.dart';

class DetecteurMontre {
  Interpreter? _detecteur;
  Interpreter? _classifieur;

  bool get estPret => _detecteur != null && _classifieur != null;

  // 1. Charger les deux modèles au démarrage
  Future<void> charger() async {
    Interpreter? detecteur;
    Interpreter? classifieur;
    try {
      detecteur = await Interpreter.fromAsset('assets/models/best_float32.tflite');
      classifieur = await Interpreter.fromAsset('assets/models/brand_classifier.tflite');
      _verifierFormats(detecteur, classifieur);
      _detecteur = detecteur;
      _classifieur = classifieur;
    } catch (e) {
      detecteur?.close();
      classifieur?.close();
      rethrow;
    }
  }

  void _verifierFormats(Interpreter detecteur, Interpreter classifieur) {
    final entree = detecteur.getInputTensor(0).shape;
    if (entree.length != 4 || entree[0] != 1 || entree[3] != 3) {
      throw StateError(
        'Format d’entrée inattendu : ${entree.join(' x ')} '
        '(format attendu : 1 x hauteur x largeur x 3).',
      );
    }
    final entreeMarque = classifieur.getInputTensor(0).shape;
    final sortieMarque = classifieur.getOutputTensor(0).shape;
    if (entreeMarque.length != 4 ||
        entreeMarque[0] != 1 ||
        entreeMarque[1] != 320 ||
        entreeMarque[2] != 320 ||
        entreeMarque[3] != 3 ||
        sortieMarque.length != 2 ||
        sortieMarque[0] != 1 ||
        sortieMarque[1] != marquesIA.length) {
      throw StateError(
        'Format inattendu pour le classifieur de marques : '
        '${entreeMarque.join(' x ')} → ${sortieMarque.join(' x ')}.',
      );
    }
  }

  // 2. Analyser une image : trouver la montre, puis deviner sa marque
  ResultatAnalyse analyser(Uint8List imageBytes) {
    final detecteur = _detecteur;
    if (detecteur == null) {
      throw StateError('Le modèle n’est pas chargé.');
    }

    final imageDecodee = img.decodeImage(imageBytes);
    if (imageDecodee == null) {
      throw const FormatException('Le fichier sélectionné n’est pas une image valide.');
    }
    final image = img.bakeOrientation(imageDecodee);

    // Redimensionner l'image en gardant ses proportions, avec des bandes grises
    final formatEntree = detecteur.getInputTensor(0).shape;
    final hauteurEntree = formatEntree[1];
    final largeurEntree = formatEntree[2];
    final scale = math.min(largeurEntree / image.width, hauteurEntree / image.height);
    final largeurReduite = (image.width * scale).round();
    final hauteurReduite = (image.height * scale).round();
    final imageReduite = img.copyResize(image, width: largeurReduite, height: hauteurReduite);
    final imageCarree = img.Image(width: largeurEntree, height: hauteurEntree);
    imageCarree.clear(img.ColorRgb8(114, 114, 114));
    final padX = ((largeurEntree - largeurReduite) / 2).round();
    final padY = ((hauteurEntree - hauteurReduite) / 2).round();
    img.compositeImage(imageCarree, imageReduite, dstX: padX, dstY: padY);

    final entree = [
      List.generate(
        hauteurEntree,
        (y) => List.generate(largeurEntree, (x) {
          final pixel = imageCarree.getPixel(x, y);
          return [pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
        }),
      ),
    ];

    final formatSortie = detecteur.getOutputTensor(0).shape;
    final sortie = List.filled(formatSortie.reduce((a, b) => a * b), 0.0)
        .reshape(formatSortie);
    detecteur.run(entree, sortie);

    final detection = _decoderDetection(
      sortie,
      formatSortie,
      largeurEntree,
      hauteurEntree,
      minimumConfidence: 0.20,
    );
    final prediction = detection == null
        ? null
        : _classerMarque(image, detection, scale, padX.toDouble(), padY.toDouble());

    return ResultatAnalyse(
      detection: detection,
      prediction: prediction,
      imageWidth: image.width,
      imageHeight: image.height,
      scale: scale,
      padX: padX.toDouble(),
      padY: padY.toDouble(),
      formatSortie: formatSortie,
    );
  }

  // 3. Découper la montre dans la photo et demander sa marque au classifieur
  PredictionMarque _classerMarque(
    img.Image image,
    Detection detection,
    double scale,
    double padX,
    double padY,
  ) {
    final classifieur = _classifieur;
    if (classifieur == null) {
      throw StateError('Le classifieur de marques n’est pas chargé.');
    }

    final cadreGauche = (detection.x - detection.width / 2 - padX) / scale;
    final cadreHaut = (detection.y - detection.height / 2 - padY) / scale;
    final cadreLargeur = detection.width / scale;
    final cadreHauteur = detection.height / scale;
    final margeX = cadreLargeur * 0.1;
    final margeY = cadreHauteur * 0.1;
    final gauche = (cadreGauche - margeX).floor().clamp(0, image.width - 1).toInt();
    final haut = (cadreHaut - margeY).floor().clamp(0, image.height - 1).toInt();
    final droite = (cadreGauche + cadreLargeur + margeX).ceil().clamp(gauche + 1, image.width).toInt();
    final bas = (cadreHaut + cadreHauteur + margeY).ceil().clamp(haut + 1, image.height).toInt();
    final decoupe = img.copyCrop(
      image,
      x: gauche,
      y: haut,
      width: droite - gauche,
      height: bas - haut,
    );

    final formatEntree = classifieur.getInputTensor(0).shape;
    final hauteurEntree = formatEntree[1];
    final largeurEntree = formatEntree[2];
    final decoupeReduite = img.copyResize(
      decoupe,
      width: largeurEntree,
      height: hauteurEntree,
      interpolation: img.Interpolation.linear,
    );
    final entree = [
      List.generate(
        hauteurEntree,
        (y) => List.generate(largeurEntree, (x) {
          final pixel = decoupeReduite.getPixel(x, y);
          return [pixel.r / 127.5 - 1, pixel.g / 127.5 - 1, pixel.b / 127.5 - 1];
        }),
      ),
    ];

    final formatSortie = classifieur.getOutputTensor(0).shape;
    final sortie = List.filled(formatSortie.reduce((a, b) => a * b), 0.0)
        .reshape(formatSortie);
    classifieur.run(entree, sortie);
    final scores = (sortie[0] as List<dynamic>)
        .map((score) => (score as num).toDouble())
        .toList();
    if (scores.length != marquesIA.length ||
        scores.any((score) => !score.isFinite || score < 0 || score > 1)) {
      throw StateError('Scores inattendus du classifieur : $scores');
    }

    var meilleur = 0;
    for (var i = 1; i < scores.length; i++) {
      if (scores[i] > scores[meilleur]) meilleur = i;
    }

    return PredictionMarque(marque: marquesIA[meilleur], confidence: scores[meilleur]);
  }

  // 4. Lire la sortie brute du détecteur et garder la meilleure détection
  Detection? _decoderDetection(
    Object sortie,
    List<int> formatSortie,
    int largeurEntree,
    int hauteurEntree, {
    double minimumConfidence = 0.15,
  }) {
    if (formatSortie.length != 3 || formatSortie[0] != 1 || formatSortie[1] < 5) {
      return null;
    }

    final canaux = (sortie as List<dynamic>)[0] as List<dynamic>;
    final xs = canaux[0] as List<dynamic>;
    final ys = canaux[1] as List<dynamic>;
    final largeurs = canaux[2] as List<dynamic>;
    final hauteurs = canaux[3] as List<dynamic>;
    final scores = canaux[4] as List<dynamic>;

    var meilleur = 0;
    var meilleurScore = -double.infinity;
    for (var i = 0; i < formatSortie[2]; i++) {
      final score = _versProbabilite((scores[i] as num).toDouble());
      if (score > meilleurScore) {
        meilleurScore = score;
        meilleur = i;
      }
    }
    if (meilleurScore < minimumConfidence) return null;

    var x = (xs[meilleur] as num).toDouble();
    var y = (ys[meilleur] as num).toDouble();
    var largeur = (largeurs[meilleur] as num).toDouble();
    var hauteur = (hauteurs[meilleur] as num).toDouble();
    if (x.abs() <= 1.5 && y.abs() <= 1.5 && largeur.abs() <= 1.5 && hauteur.abs() <= 1.5) {
      x *= largeurEntree;
      y *= hauteurEntree;
      largeur *= largeurEntree;
      hauteur *= hauteurEntree;
    }

    return Detection(x: x, y: y, width: largeur, height: hauteur, confidence: meilleurScore);
  }

  double _versProbabilite(double score) {
    if (score >= 0 && score <= 1) return score;
    return 1 / (1 + math.exp(-score));
  }

  // 5. Libérer la mémoire des modèles
  void fermer() {
    _detecteur?.close();
    _classifieur?.close();
  }
}