import 'package:flutter/material.dart';

extension OutilsContext on BuildContext {
  bool get estSombre => Theme.of(this).brightness == Brightness.dark;

  void afficherMessage(String message, {Color? couleur}) {
    if (!mounted) return;
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: couleur),
    );
  }

  void afficherSucces(String message) => afficherMessage(message, couleur: Colors.green);

  void afficherErreur(String message) => afficherMessage(message, couleur: Colors.red);
}

extension OutilsDate on DateTime {
  String get formatBdd =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  String get formatAffichage =>
      '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';

  String get formatAffichageHeure =>
      '$formatAffichage ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}