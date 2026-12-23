import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../modeles/detection.dart';

class PeintreDetection extends CustomPainter {
  final ResultatAnalyse? resultat;
  final String? etiquette;

  const PeintreDetection({required this.resultat, this.etiquette});

  @override
  void paint(Canvas canvas, Size size) {
    final resultat = this.resultat;
    final detection = resultat?.detection;
    if (resultat == null || detection == null) return;

    // Où se trouve la photo dans le cadre (elle est centrée et réduite)
    final largeurImage = resultat.imageWidth.toDouble();
    final hauteurImage = resultat.imageHeight.toDouble();
    final echelle = math.min(size.width / largeurImage, size.height / hauteurImage);
    final largeurAffichee = largeurImage * echelle;
    final hauteurAffichee = hauteurImage * echelle;
    final imageGauche = (size.width - largeurAffichee) / 2;
    final imageHaut = (size.height - hauteurAffichee) / 2;

    // Replacer le cadre de l'IA sur la photo affichée
    final gaucheOrigine = (detection.x - detection.width / 2 - resultat.padX) / resultat.scale;
    final hautOrigine = (detection.y - detection.height / 2 - resultat.padY) / resultat.scale;
    final largeurOrigine = detection.width / resultat.scale;
    final hauteurOrigine = detection.height / resultat.scale;
    final cadre = Rect.fromLTWH(
      imageGauche + gaucheOrigine / largeurImage * largeurAffichee,
      imageHaut + hautOrigine / hauteurImage * hauteurAffichee,
      largeurOrigine / largeurImage * largeurAffichee,
      hauteurOrigine / hauteurImage * hauteurAffichee,
    );

    canvas.drawRect(
      cadre,
      Paint()
        ..color = const Color(0xFF00E676)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // L'étiquette avec la marque, au-dessus du cadre
    final texte = etiquette;
    if (texte == null) return;
    final peintreTexte = TextPainter(
      text: TextSpan(
        text: texte,
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final largeurEtiquette = peintreTexte.width + 10;
    final hauteurEtiquette = peintreTexte.height + 6;
    final zoneEtiquette = Rect.fromLTWH(
      cadre.left.clamp(0, math.max(0, size.width - largeurEtiquette)).toDouble(),
      math.max(0, cadre.top - hauteurEtiquette).toDouble(),
      largeurEtiquette,
      hauteurEtiquette,
    );
    canvas.drawRect(zoneEtiquette, Paint()..color = const Color(0xFF00A854));
    peintreTexte.paint(canvas, zoneEtiquette.topLeft + const Offset(5, 3));
  }

  @override
  bool shouldRepaint(covariant PeintreDetection ancien) =>
      ancien.resultat != resultat || ancien.etiquette != etiquette;
}