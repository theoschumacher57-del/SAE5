import 'package:flutter/material.dart';

const Map<String, Map<String, String>> traductions = {
  'fr' : {

    //Préférences
    'preferences': "Préférences d'Affichage",
    'mode_sombre': 'Mode sombre',
    'langue': 'Langue',

    // Profil
    'utilisateur_defaut' : 'Utilisateur ChronoDex',
    'mon_compte' : 'Mon Compte',
    'infos_perso' : 'Informations Personnelles',
    'activites' : 'Activités',
    'historique' : 'Historique des scans',

    // Informations personnelles
    'adresse_email' : 'Adresse e-mail',
    'identifiant' : 'Identifiant',
    'nom' : 'Nom',
    'prenom' : 'Prénom',
    'date_naissance' : 'Date de naissance',
    'format_date' : 'JJ/MM/AAAA',
    'enregistrer' : 'Enregistrer',
    'champ_obligatoire' : 'Veuillez remplir ce champ',
    'infos_enregistrees' : 'Informations enregistrées ✅',
    'profil_introuvable' : "Aucun profil trouvé : vos informations n'ont pas été enregistrées",
    'erreur_chargement' : 'Erreur de chargement',
    'erreur_enregistrement' : 'Erreur lors de l\'enregistrement',
    'annuler' : 'Annuler',
    'valider' : 'Valider',
    'changer_mdp' : 'Changer le mot de passe',
    'nouveau_mdp' : 'Nouveau mot de passe (8 caractères minimum)',
    'confirmer_mdp' : 'Confirmer le mot de passe',
    'mdp_trop_court' : 'Le mot de passe doit faire au moins 8 caractères',
    'mdp_differents' : 'Les mots de passe ne correspondent pas',
    'mdp_change' : 'Mot de passe modifié ✅',
    'erreur_mdp' : 'Erreur lors du changement de mot de passe',


    // Scan
    'appareil_photo': 'Appareil Photo',
    'importer_image': 'Importez une image',
    'scan': 'Scan',
    'historique_court': 'Historique',
    'modele_chargement': 'Chargement du modèle...',
    'modele_pret': 'Modèle prêt',
    'modele_erreur': 'Erreur : impossible de charger le modèle',
    'modele_non_charge': "Le modèle n'est pas chargé.",
    'analyse_terminee': 'Analyse terminée',
    'infos_scan': 'Informations du scan',
    'sortie': 'Sortie',
    'aucune_detection': 'Aucune détection fiable.',
    'montre_detectee': 'Montre détectée',
    'marque_experimentale': 'Marque estimée (expérimentale)',
    'autre_marque': 'Autre marque',
    'score_marque': 'Score du modèle (non calibré)',
    'aucune': 'aucune',
    'erreur_analyse': "Erreur pendant l'analyse",
    'montre': 'Montre',
    'confiance' : 'Confiance',
    'sauvegarder_scan' : 'Sauvegarder le scan',
    'scan_deja_sauvegarde' : 'Scan sauvegardé',
    'scan_sauvegarde' : 'Scan enregistré dans l\'historique ✅',
    'erreur_sauvegarde' : 'Erreur lors de la sauvegarde',

    //Historique
    'historique_vide' : 'Aucun scan enregistré pour l\'instant',

    // Carte de détail d'un scan
    'marque_non_identifiee' : 'Marque non identifiée',
    'marque_reconnue' : 'Marque reconnue',
    'scanne_le' : 'Scanné le',
    'confiance_montre' : 'Confiance montre',
    'confiance_marque' : 'Confiance marque',
    'prix_indicatif' : 'Prix indicatif',
    'creation' : 'Création',
    'fermer' : 'Fermer',

    // Suppression d'un scan
    'scan_supprime' : 'Scan supprimé',
    'erreur_suppression' : 'Erreur lors de la suppression',
    'supprimer' : 'Supprimer',
    'supprimer_scan_titre' : 'Supprimer ce scan ?',
    'supprimer_scan_texte' : 'Le scan et sa photo seront définitivement supprimés.',

  },
  'en': {

    // Préférences
    'preferences': 'Display Preferences',
    'mode_sombre': 'Dark mode',
    'langue': 'Language',

    //Profil
    'utilisateur_defaut' : 'ChronoDex User',
    'mon_compte' : 'My Account',
    'infos_perso' : 'Personal Information',
    'activites' : 'Activities',
    'historique' : 'Scan History',

    // Informations personnelles
    'adresse_email' : 'Email address',
    'identifiant' : 'Username',
    'nom' : 'Last name',
    'prenom' : 'First name',
    'date_naissance' : 'Date of birth',
    'format_date' : 'DD/MM/YYYY',
    'enregistrer' : 'Save',
    'champ_obligatoire' : 'Please fill in this field',
    'infos_enregistrees' : 'Information saved ✅',
    'profil_introuvable' : 'No profile found: your information was not saved',
    'erreur_chargement' : 'Loading Error',
    'erreur_enregistrement' : 'Error while saving',
    'annuler' : 'Cancel',
    'valider' : 'Confirm',
    'changer_mdp' : 'Change password',
    'nouveau_mdp' : 'New password (8 characters minimum)',
    'confirmer_mdp' : 'Confirm password',
    'mdp_trop_court' : 'Password must be at least 8 characters',
    'mdp_differents' : 'Passwords do not match',
    'mdp_change' : 'Password changed ✅',
    'erreur_mdp' : 'Error while changing password',

    // Page de scan
    'appareil_photo': 'Camera',
    'importer_image': 'Import an image',
    'scan': 'Scan',
    'historique_court': 'History',
    'modele_chargement': 'Loading model...',
    'modele_pret': 'Model ready',
    'modele_erreur': 'Error: unable to load the model',
    'modele_non_charge': 'The model is not loaded.',
    'analyse_terminee': 'Analysis complete',
    'infos_scan': 'Scan information',
    'sortie': 'Output',
    'aucune_detection': 'No reliable detection.',
    'montre_detectee': 'Watch detected',
    'marque_experimentale': 'Estimated brand (experimental)',
    'autre_marque': 'Other brand',
    'score_marque': 'Model score (uncalibrated)',
    'aucune': 'none',
    'erreur_analyse': 'Error during analysis',
    'montre': 'Watch',
    'confiance' : 'Confidence',
    'sauvegarder_scan' : 'Save scan',
    'scan_deja_sauvegarde' : 'Scan saved',
    'scan_sauvegarde' : 'Scan saved to history ✅',
    'erreur_sauvegarde' : 'Error while saving',

    //Historique
    'historique_vide' : 'No saved scans yet',

    // Carte de détail d'un scan
    'marque_non_identifiee' : 'Unidentified brand',
    'marque_reconnue' : 'Brand recognised',
    'scanne_le' : 'Scanned on',
    'confiance_montre' : 'Watch confidence',
    'confiance_marque' : 'Brand confidence',
    'prix_indicatif' : 'Estimated price',
    'creation' : 'Founded',
    'fermer' : 'Close',

    // Suppression d'un scan
    'scan_supprime' : 'Scan deleted',
    'erreur_suppression' : 'Error while deleting',
    'supprimer' : 'Delete',
    'supprimer_scan_titre' : 'Delete this scan?',
    'supprimer_scan_texte' : 'The scan and its photo will be permanently deleted.',
  },
};

String tr(BuildContext context, String cle){
  final code = Localizations.localeOf(context).languageCode;
  return traductions[code]?[cle] ?? cle;
}
