// Une marque que le classifieur sait reconnaître.
// nom == null veut dire "autre marque" (aucune marque précise).
class MarqueIA {
  final String classe;
  final String? nom;

  const MarqueIA({required this.classe, this.nom});

  bool get estReconnue => nom != null;
}

// Les classes du classifieur, DANS L'ORDRE de sa sortie.
// Pour ajouter une marque (ex : Pulsar) : réentraîner le modèle,
// puis ajouter une ligne ici, à la bonne position.
const marquesIA = [
  MarqueIA(classe: 'seiko', nom: 'Seiko'),
  MarqueIA(classe: 'tommy_hilfiger', nom: 'Tommy Hilfiger'),
  MarqueIA(classe: 'autre'),
];

// La montre trouvée par le détecteur (position du cadre et confiance)
class Detection {
  final double x;
  final double y;
  final double width;
  final double height;
  final double confidence;

  const Detection({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.confidence,
  });
}

// La marque devinée par le classifieur
class PredictionMarque {
  final MarqueIA marque;
  final double confidence;

  const PredictionMarque({required this.marque, required this.confidence});
}

// Tout ce que renvoie une analyse d'image
class ResultatAnalyse {
  final Detection? detection;
  final PredictionMarque? prediction;
  final int imageWidth;
  final int imageHeight;
  final double scale;
  final double padX;
  final double padY;
  final List<int> formatSortie;

  const ResultatAnalyse({
    required this.detection,
    required this.prediction,
    required this.imageWidth,
    required this.imageHeight,
    required this.scale,
    required this.padX,
    required this.padY,
    required this.formatSortie,
  });
}