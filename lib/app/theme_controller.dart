import 'package:flutter/material.dart';
import 'couleurs.dart';

final ValueNotifier<ThemeMode> modeTheme = ValueNotifier(ThemeMode.light);

final ThemeData themeClair = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Couleurs.violet),
);

