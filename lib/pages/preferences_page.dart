import 'package:flutter/material.dart';
import '../app/theme_controller.dart';
import '../app/langue_controller.dart';
import '../app/traductions.dart';
import '../app/couleurs.dart';
import '../widgets/barres.dart';

class PreferencesPage extends StatelessWidget{
    const PreferencesPage({super.key});

    @override
    Widget build(BuildContext context){
        return Scaffold(
            appBar: barreTitre(tr(context, 'preferences')),
            body: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                    Card(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                        ),
                        child: ValueListenableBuilder<ThemeMode>(
                            valueListenable: modeTheme, 
                            builder: (context, mode, child){
                                return SwitchListTile(
                                    secondary: const Icon(Icons.dark_mode_outlined, color:  Couleurs.indigo),
                                    title: Text(tr(context, 'mode_sombre')),
                                    value: mode == ThemeMode.dark,
                                    onChanged: (active){
                                        modeTheme.value = active ? ThemeMode.dark : ThemeMode.light;    
                                    },
                                    );
                            }),
                    ),
                    const SizedBox(height: 12),

                    Card(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                            leading: const Icon(Icons.language, color : Couleurs.indigo),
                            title: Text(tr(context, 'langue')),
                            trailing: DropdownButton(
                                value: langue.value,
                                underline: const SizedBox(),
                                items : const [
                                    DropdownMenuItem(value : Locale('fr'), child : Text('Français')),
                                    DropdownMenuItem(value : Locale('en'), child : Text('English')),
                                ],
                                onChanged: (nouvelleLangue){
                                    if (nouvelleLangue != null) {
                                        langue.value = nouvelleLangue;
                                    }
                                }),
                        ),
                    )
                ],
            ),
        );
    }
}