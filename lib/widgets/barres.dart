import 'package:flutter/material.dart';
import '../app/couleurs.dart';

AppBar barreTitre(String titre) {
  return AppBar(
    title: Text(
      titre,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
    centerTitle: true,
    backgroundColor: Couleurs.carteSombre,
    elevation: 0,
    iconTheme: const IconThemeData(color: Colors.white),
  );
}

AppBar barreRetour(BuildContext context) {
  return AppBar(
    backgroundColor: Colors.white,
    elevation: 0,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back, color: Couleurs.texteFonce),
      onPressed: () => Navigator.pop(context),
    ),
  );
}