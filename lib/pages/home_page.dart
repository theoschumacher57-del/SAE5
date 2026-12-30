import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'profil_page.dart';
import '../app/traductions.dart';
import '../app/couleurs.dart';
import '../outils/outils.dart';
import '../widgets/bouton_principal.dart';
import '../services/scan_service.dart';
import '../modeles/detection.dart';
import '../services/detecteur_montre.dart';
import '../widgets/peintre_detection.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Uint8List? _imageBytes;
  final ImagePicker _picker = ImagePicker();

  String _modelStatus = 'Chargement du modèle...';
  String? _inferenceResult;
  bool _isAnalyzing = false;
  bool _sauvegardeEnCours = false;
  bool _scanSauvegarde = false;
  final _scanService = ScanService();
  final _detecteur = DetecteurMontre();
  ResultatAnalyse? _resultat;

  @override
  void initState() {
    super.initState();
    _loadModel(); // Chargement du modèle au démarrage
  }

  // 1. Fonction pour charger le modèle tflite
  Future<void> _loadModel() async {
    try {
      await _detecteur.charger();
      if (mounted) {
        setState(() => _modelStatus = '');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _modelStatus = 'Erreur : impossible de charger le modèle';
          _inferenceResult = e.toString();
        });
      }
    }
  }

    Future<void> _runInference(Uint8List imageBytes) async {
    if (!_detecteur.estPret) {
      setState(() => _inferenceResult = 'Le modèle n’est pas chargé.');
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _inferenceResult = null;
      _resultat = null;
      _scanSauvegarde = false;
    });

    try {
      final resultat = _detecteur.analyser(imageBytes);
      if (mounted) {
        setState(() {
          _resultat = resultat;
          _inferenceResult = _texteResultat(resultat);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _inferenceResult = 'Erreur pendant l’analyse : $e');
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  // Le nom affiché d'une marque (traduit pour "autre")
  String _nomMarque(PredictionMarque prediction) =>
      prediction.marque.nom ?? tr(context, 'autre_marque');

  // Le texte affiché sous la photo après l'analyse
  String _texteResultat(ResultatAnalyse resultat) {
    final detection = resultat.detection;
    final prediction = resultat.prediction;
    final lignes = [
      tr(context, 'analyse_terminee'),
      '${tr(context, 'sortie')} : ${resultat.formatSortie.join(' x ')}',
      detection == null ? tr(context, 'aucune_detection') : tr(context, 'montre_detectee'),
      '${tr(context, 'confiance')} : ${detection == null ? tr(context, 'aucune') : '${(detection.confidence * 100).toStringAsFixed(1)} %'}',
      if (prediction != null) ...[
        '${tr(context, 'marque_experimentale')} : ${_nomMarque(prediction)}',
        '${tr(context, 'score_marque')} : ${(prediction.confidence * 100).toStringAsFixed(1)} %',
      ],
    ];
    return lignes.join('\n');
  }

   // Le texte affiché au-dessus du cadre vert, ex : "Seiko 87%"
  String? _etiquetteMarque() {
    final prediction = _resultat?.prediction;
    if (prediction == null) return null;
    return '${_nomMarque(prediction)} ${(prediction.confidence * 100).toStringAsFixed(0)}%';
  }

  //Fonction pour enregistrer le scan
  Future<void> _sauvegarderScan() async {
    if (_imageBytes == null) return;

    setState(() => _sauvegardeEnCours = true);
    try {
      // La marque n'est enregistrée que si l'IA en a reconnu une
      final prediction = _resultat?.prediction;
      String? classeMarque;
      double? scoreMarque;
      if (prediction != null && prediction.marque.estReconnue) {
        classeMarque = prediction.marque.classe;
        scoreMarque = prediction.confidence;
      }

      await _scanService.sauvegarder(
        image: _imageBytes!,
        score: _resultat?.detection?.confidence,
        classeMarque: classeMarque,
        scoreMarque: scoreMarque,
      );

      if (!mounted) return;
      setState(() => _scanSauvegarde = true);
      context.afficherSucces(tr(context, 'scan_sauvegarde'));
    }catch(e){
      if(!mounted) return;
     context.afficherErreur('${tr(context, 'erreur_sauvegarde')} : $e');
    }finally{
      if(mounted) setState(() => _sauvegardeEnCours = false);
    }
  }

  // Fonction pour ouvrir la caméra et récupérer la photo
  Future<void> _pickImageFromCamera() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      final bytes = await photo.readAsBytes();
      setState(() {
        _imageBytes = bytes;
      });
      // Lancement de l'analyse IA
      await _runInference(bytes);
    }
  }

  Future<void> _pickImageFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _imageBytes = bytes;
      });
      // Lancement de l'analyse IA
      await _runInference(bytes);
    }
  }


  @override
  void dispose() {
    _detecteur.fermer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final estSombre = context.estSombre;
    return Scaffold(
      backgroundColor: estSombre ? Couleurs.fondSombre : Couleurs.fondClairAccueil,
      appBar: AppBar(
        backgroundColor: estSombre ? Couleurs.fondSombre : Couleurs.fondClairAccueil,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              Icons.person,
              color: estSombre ? Colors.white : Couleurs.texteFonce,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  //Titre de l'application
                  Text(
                    'ChronoDex',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: estSombre ? Colors.white : Couleurs.texteFonce,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Couleurs.texteFonce,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _imageBytes != null
                            ? CustomPaint(
                                foregroundPainter: PeintreDetection(
                                  resultat: _resultat,
                                  etiquette: _etiquetteMarque(),
                                ),
                                child: Image.memory(
                                  _imageBytes!,
                                  fit: BoxFit.contain,
                                ),
                              )
                            : const Center(
                                child: Icon(
                                  Icons.camera_alt,
                                  size: 80,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (_modelStatus.isNotEmpty)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _modelStatus,
                        style: TextStyle(
                          color: _modelStatus.startsWith('Erreur')
                              ? Colors.red
                              : Couleurs.texteFonce,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (_isAnalyzing) ...[
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                  ],
                  if (_inferenceResult != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: estSombre ? Couleurs.carteSombre : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ExpansionTile(
                        initiallyExpanded: true,
                        shape: const Border(),
                        collapsedShape: const Border(),
                        title: Text(
                          tr(context, 'infos_scan'),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: SelectableText(_inferenceResult!),
                          ),
                        ],
                      ),
                    ),
                  ],

                    if (_imageBytes != null && _inferenceResult != null && !_isAnalyzing)...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: (_sauvegardeEnCours || _scanSauvegarde)
                          ? null
                          : _sauvegarderScan,
                        icon: _sauvegardeEnCours
                        ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      :Icon(_scanSauvegarde ? Icons.check : Icons.bookmark_add_outlined),
                      label: Text(
                        _scanSauvegarde
                          ? tr(context, 'scan_deja_sauvegarde')
                          : tr(context, 'sauvegarder_scan'),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Couleurs.violet,
                          side : const BorderSide(color: Color(0xFF6C63FF), width: 1.5),
                          padding : const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius : BorderRadius.circular(8),
                          ),
                        ),
                        ),
                        ),
                  ],
                  const SizedBox(height: 16),


                  // Bouton appareil photo
                  BoutonPrincipal(
                    texte: tr(context, 'appareil_photo'),
                    onPressed: _isAnalyzing ? null : _pickImageFromCamera,
                    hauteur: 44,
                  ),
                  const SizedBox(height: 12),

                  // Bouton importer une image
                  BoutonPrincipal(
                    texte: tr(context, 'importer_image'),
                    onPressed: _isAnalyzing ? null : _pickImageFromGallery,
                    hauteur: 44,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
