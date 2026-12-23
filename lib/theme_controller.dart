import 'package:flutter/material.dart';

final ValueNotifier<ThemeMode> modeTheme = ValueNotifier(ThemeMode.light);

final ThemeData themeClair = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C63FF)),
);

