import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:math' as math;
import 'dart:typed_data';
import 'profil_page.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'traductions.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'historique_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Uint8List? _imageBytes;
  final ImagePicker _picker = ImagePicker();

  int _currentIndex = 0;

  Interpreter? _interpreter;
  Interpreter? _brandInterpreter;
  String _modelStatus = 'Chargement du modèle...';
  String? _inferenceResult;
  bool _isAnalyzing = false;
  bool _sauvegardeEnCours = false;
  bool _scanSauvegarde = false;
  _Detection? _detection;
  _BrandPrediction? _brandPrediction;
  int _imageWidth = 1;
  int _imageHeight = 1;
  double _inputScale = 1;
  double _inputPadX = 0;
  double _inputPadY = 0;

  @override
  void initState() {
    super.initState();
    _loadModel(); // Chargement du modèle au démarrage
  }

  // 1. Fonction pour charger le modèle tflite
  Future<void> _loadModel() async {
    Interpreter? detector;
    Interpreter? brandClassifier;
    try {
      detector = await Interpreter.fromAsset(
        'assets/models/best_float32.tflite',
      );
      brandClassifier = await Interpreter.fromAsset(
        'assets/models/brand_classifier.tflite',
      );
      final inputShape = detector.getInputTensor(0).shape;
      if (inputShape.length != 4 || inputShape[0] != 1 || inputShape[3] != 3) {
        throw StateError(
          'Format d’entrée inattendu : ${inputShape.join(' x ')} '
          '(format attendu : 1 x hauteur x largeur x 3).',
        );
      }
      final brandInputShape = brandClassifier.getInputTensor(0).shape;
      final brandOutputShape = brandClassifier.getOutputTensor(0).shape;
      if (brandInputShape.length != 4 ||
          brandInputShape[0] != 1 ||
          brandInputShape[1] != 320 ||
          brandInputShape[2] != 320 ||
          brandInputShape[3] != 3 ||
          brandOutputShape.length != 2 ||
          brandOutputShape[0] != 1 ||
          brandOutputShape[1] != 3) {
        throw StateError(
          'Format inattendu pour le classifieur de marques : '
          '${brandInputShape.join(' x ')} → ${brandOutputShape.join(' x ')}.',
        );
      }
      _interpreter = detector;
      _brandInterpreter = brandClassifier;
      detector = null;
      brandClassifier = null;
      if (mounted) {
        setState(() {
          _modelStatus = 'Détecteur et classifieur de marques prêts';
        });
      }
    } catch (e) {
      detector?.close();
      brandClassifier?.close();
      _interpreter?.close();
      _brandInterpreter?.close();
      _interpreter = null;
      _brandInterpreter = null;
      if (mounted) {
        setState(() {
          _modelStatus = 'Erreur : impossible de charger le modèle';
          _inferenceResult = e.toString();
        });
      }
    }
  }

  Future<void> _runInference(Uint8List imageBytes) async {
    if (_interpreter == null) {
      if (mounted) {
        setState(() {
          _inferenceResult = 'Le modèle n’est pas chargé.';
        });
      }
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _inferenceResult = null;
      _detection = null;
      _brandPrediction = null;
      _scanSauvegarde = false;
    });

    try {
      final decodedImage = img.decodeImage(imageBytes);
      if (decodedImage == null) {
        throw const FormatException(
          'Le fichier sélectionné n’est pas une image valide.',
        );
      }
      final originalImage = img.bakeOrientation(decodedImage);

      final inputShape = _interpreter!.getInputTensor(0).shape;
      final inputHeight = inputShape[1];
      final inputWidth = inputShape[2];
      final scale = math.min(
        inputWidth / originalImage.width,
        inputHeight / originalImage.height,
      );
      final resizedWidth = (originalImage.width * scale).round();
      final resizedHeight = (originalImage.height * scale).round();
      final resizedImage = img.copyResize(
        originalImage,
        width: resizedWidth,
        height: resizedHeight,
      );
      final letterboxedImage = img.Image(
        width: inputWidth,
        height: inputHeight,
      );
      letterboxedImage.clear(img.ColorRgb8(114, 114, 114));
      final padX = ((inputWidth - resizedWidth) / 2).round();
      final padY = ((inputHeight - resizedHeight) / 2).round();
      img.compositeImage(
        letterboxedImage,
        resizedImage,
        dstX: padX,
        dstY: padY,
      );
      _inputScale = scale;
      _inputPadX = padX.toDouble();
      _inputPadY = padY.toDouble();

      var input = List.generate(
        1,
        (batch) => List.generate(
          inputHeight,
          (y) => List.generate(inputWidth, (x) {
            var pixel = letterboxedImage.getPixel(x, y);
            return [pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
          }),
        ),
      );

      final outputShape = _interpreter!.getOutputTensor(0).shape;
      final output = List.filled(
        outputShape.reduce((a, b) => a * b),
        0.0,
      ).reshape(outputShape);
      _interpreter!.run(input, output);
      final newDetection = _decodeDetection(
        output,
        outputShape,
        inputWidth,
        inputHeight,
        minimumConfidence: 0.20,
      );
      _detection = newDetection;
      final newBrandPrediction = newDetection == null
          ? null
          : _classifyBrand(
              originalImage,
              newDetection,
              scale,
              padX.toDouble(),
              padY.toDouble(),
            );
      _brandPrediction = newBrandPrediction;

      if (mounted) {
        setState(() {
          final selectedDetection = _detection;
          final selectedBrand = _brandPrediction;
          _inferenceResult =
              '${tr(context, 'analyse_terminee')}\n'
              '${tr(context, 'sortie')} : ${outputShape.join(' x ')}\n'
              '${selectedDetection == null ? tr(context, 'aucune_detection') : tr(context, 'montre_detectee')}\n'
              '${tr(context, 'confiance')} : '
              '${selectedDetection == null ? tr(context, 'aucune') : '${(selectedDetection.confidence * 100).toStringAsFixed(1)} %'}'
              '${selectedBrand == null ? '' : '\n${tr(context, 'marque_experimentale')} : ${selectedBrand.name}\n${tr(context, 'score_marque')} : ${(selectedBrand.confidence * 100).toStringAsFixed(1)} %'}';

        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _inferenceResult = 'Erreur pendant l’analyse : $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  _BrandPrediction _classifyBrand(
    img.Image originalImage,
    _Detection detection,
    double inputScale,
    double inputPadX,
    double inputPadY,
  ) {
    final interpreter = _brandInterpreter;
    if (interpreter == null) {
      throw StateError('Le classifieur de marques n’est pas chargé.');
    }

    final boxLeft =
        (detection.x - detection.width / 2 - inputPadX) / inputScale;
    final boxTop =
        (detection.y - detection.height / 2 - inputPadY) / inputScale;
    final boxWidth = detection.width / inputScale;
    final boxHeight = detection.height / inputScale;
    final marginX = boxWidth * 0.1;
    final marginY = boxHeight * 0.1;
    final left = (boxLeft - marginX)
        .floor()
        .clamp(0, originalImage.width - 1)
        .toInt();
    final top = (boxTop - marginY)
        .floor()
        .clamp(0, originalImage.height - 1)
        .toInt();
    final right = (boxLeft + boxWidth + marginX)
        .ceil()
        .clamp(left + 1, originalImage.width)
        .toInt();
    final bottom = (boxTop + boxHeight + marginY)
        .ceil()
        .clamp(top + 1, originalImage.height)
        .toInt();
    final crop = img.copyCrop(
      originalImage,
      x: left,
      y: top,
      width: right - left,
      height: bottom - top,
    );
    final brandInputShape = interpreter.getInputTensor(0).shape;
    final brandInputHeight = brandInputShape[1];
    final brandInputWidth = brandInputShape[2];
    final resizedCrop = img.copyResize(
      crop,
      width: brandInputWidth,
      height: brandInputHeight,
      interpolation: img.Interpolation.linear,
    );
    final input = [
      List.generate(
        brandInputHeight,
        (y) => List.generate(brandInputWidth, (x) {
          final pixel = resizedCrop.getPixel(x, y);
          return [
            pixel.r / 127.5 - 1,
            pixel.g / 127.5 - 1,
            pixel.b / 127.5 - 1,
          ];
        }),
      ),
    ];

    final outputShape = interpreter.getOutputTensor(0).shape;
    final output = List.filled(
      outputShape.reduce((a, b) => a * b),
      0.0,
    ).reshape(outputShape);
    interpreter.run(input, output);
    final scores = (output[0] as List<dynamic>)
        .map((score) => (score as num).toDouble())
        .toList();
    if (scores.length != 3 ||
        scores.any((score) => !score.isFinite || score < 0 || score > 1)) {
      throw StateError('Scores inattendus du classifieur : $scores');
    }

    var predictedIndex = 0;
    for (var index = 1; index < scores.length; index++) {
      if (scores[index] > scores[predictedIndex]) {
        predictedIndex = index;
      }
    }

    final classes = ['seiko', 'tommy_hilfiger', 'autre'];

    final brandNames = [
      'Seiko',
      'Tommy Hilfiger',
      tr(context, 'autre_marque'),
    ];
    return _BrandPrediction(
      classe: classes[predictedIndex],
      name: brandNames[predictedIndex],
      confidence: scores[predictedIndex],
    );
  }

  _Detection? _decodeDetection(
    Object output,
    List<int> outputShape,
    int inputWidth,
    int inputHeight, {
    double minimumConfidence = 0.15,
  }) {
    if (outputShape.length != 3 || outputShape[0] != 1 || outputShape[1] < 5) {
      return null;
    }

    final batch = output as List<dynamic>;
    final channels = batch[0] as List<dynamic>;
    final xValues = channels[0] as List<dynamic>;
    final yValues = channels[1] as List<dynamic>;
    final widthValues = channels[2] as List<dynamic>;
    final heightValues = channels[3] as List<dynamic>;
    final scoreValues = channels[4] as List<dynamic>;

    var bestIndex = 0;
    var bestScore = -double.infinity;
    for (var index = 0; index < outputShape[2]; index++) {
      final score = _toProbability((scoreValues[index] as num).toDouble());
      if (score > bestScore) {
        bestScore = score;
        bestIndex = index;
      }
    }

    var x = (xValues[bestIndex] as num).toDouble();
    var y = (yValues[bestIndex] as num).toDouble();
    var width = (widthValues[bestIndex] as num).toDouble();
    var height = (heightValues[bestIndex] as num).toDouble();
    if (x.abs() <= 1.5 &&
        y.abs() <= 1.5 &&
        width.abs() <= 1.5 &&
        height.abs() <= 1.5) {
      x *= inputWidth;
      y *= inputHeight;
      width *= inputWidth;
      height *= inputHeight;
    }
    if (bestScore < minimumConfidence) {
      return null;
    }

    return _Detection(
      x: x,
      y: y,
      width: width,
      height: height,
      confidence: bestScore,
    );
  }

  double _toProbability(double score) {
    if (score >= 0 && score <= 1) {
      return score;
    }
    return 1 / (1 + math.exp(-score));
  }

  //Fonction pour enregistrer le scan
  Future<void> _sauvegarderScan() async{
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null || _imageBytes == null) return;

    setState(() => _sauvegardeEnCours = true);
    try{
      // On envoie la photo dans le dossier utilisateur
      final chemin = '${user.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await supabase.storage.from('scans').uploadBinary(chemin, _imageBytes!);

      //Récupération de l'adresse de la photo
      final imageUrl = supabase.storage.from("scans").getPublicUrl(chemin);

      // Recherche de la marque reconnue dans la table marques
      final prediction = _brandPrediction;
      int? marqueId;
      double? scoreMarque;
      if (prediction != null && prediction.classe != 'autre') {
        final ligne = await supabase
            .from('marques')
            .select('id')
            .eq('class_name', prediction.classe)
            .maybeSingle();
        marqueId = ligne?['id'] as int?;
        scoreMarque = prediction.confidence;
      }

      //Ajout d'une ligne dans la table history
      await supabase.from('history').insert({
        'user_id': user.id,
        'score': _detection?.confidence,
        'image_url': imageUrl,
        'marque_id': marqueId,
        'score_marque': scoreMarque,
      });

      if(!mounted) return;
      setState(() => _scanSauvegarde = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(context, 'scan_sauvegarde')),
          backgroundColor: Colors.green,
          ),
      );
    }catch(e){
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${tr(context, 'erreur_sauvegarde')} : $e'),
          backgroundColor: Colors.red,
          ),
          );
    }finally{
      if(mounted) setState(() => _sauvegardeEnCours = false);
    }
  }

  // Fonction pour ouvrir la caméra et récupérer la photo
  Future<void> _pickImageFromCamera() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      final bytes = await photo.readAsBytes();
      _updateImageSize(bytes);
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
      _updateImageSize(bytes);
      setState(() {
        _imageBytes = bytes;
      });
      // Lancement de l'analyse IA
      await _runInference(bytes);
    }
  }

  void _updateImageSize(Uint8List bytes) {
    final decodedImage = img.decodeImage(bytes);
    if (decodedImage != null) {
      final image = img.bakeOrientation(decodedImage);
      _imageWidth = image.width;
      _imageHeight = image.height;
    }
  }

  @override
  void dispose() {
    _interpreter?.close(); // Libérer la mémoire du modèle à la fermeture
    _brandInterpreter?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final estSombre = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: estSombre ? Color(0xFF0F172A) : Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: estSombre ? Color(0xFF0F172A) : Color(0xFFF5F6F8),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              Icons.person,
              color: estSombre ? Colors.white : Color(0XFF2D3748),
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
                      color: estSombre ? Colors.white : Color(0xFF2D3748),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D3748),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _imageBytes != null
                            ? CustomPaint(
                                foregroundPainter: _DetectionPainter(
                                  detection: _detection,
                                  brandPrediction: _brandPrediction,
                                  imageWidth: _imageWidth.toDouble(),
                                  imageHeight: _imageHeight.toDouble(),
                                  inputScale: _inputScale,
                                  inputPadX: _inputPadX,
                                  inputPadY: _inputPadY,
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

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _modelStatus,
                      style: TextStyle(
                        color: _modelStatus.startsWith('Erreur')
                            ? Colors.red
                            : const Color(0xFF2D3748),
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
                        color: estSombre ? Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SelectableText(_inferenceResult!),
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
                          foregroundColor : const Color(0xFF6C63FF),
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
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isAnalyzing ? null : _pickImageFromCamera,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        tr(context, 'appareil_photo'),
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  //Bouton IMportez une image
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isAnalyzing ? null : _pickImageFromGallery,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        tr(context, 'importer_image'),
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Detection {
  const _Detection({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.confidence,
  });

  final double x;
  final double y;
  final double width;
  final double height;
  final double confidence;
}

class _BrandPrediction {
  const _BrandPrediction({required this.classe, required this.name, required this.confidence});

  final String classe;
  final String name;
  final double confidence;
}

class _DetectionPainter extends CustomPainter {
  const _DetectionPainter({
    required this.detection,
    required this.brandPrediction,
    required this.imageWidth,
    required this.imageHeight,
    required this.inputScale,
    required this.inputPadX,
    required this.inputPadY,
  });

  final _Detection? detection;
  final _BrandPrediction? brandPrediction;
  final double imageWidth;
  final double imageHeight;
  final double inputScale;
  final double inputPadX;
  final double inputPadY;

  @override
  void paint(Canvas canvas, Size size) {
    if (detection == null) return;

    final imageScale = math.min(
      size.width / imageWidth,
      size.height / imageHeight,
    );
    final displayedWidth = imageWidth * imageScale;
    final displayedHeight = imageHeight * imageScale;
    final imageLeft = (size.width - displayedWidth) / 2;
    final imageTop = (size.height - displayedHeight) / 2;

    final originalBoxLeft =
        (detection!.x - detection!.width / 2 - inputPadX) / inputScale;
    final originalBoxTop =
        (detection!.y - detection!.height / 2 - inputPadY) / inputScale;
    final originalBoxWidth = detection!.width / inputScale;
    final originalBoxHeight = detection!.height / inputScale;
    final boxLeft = imageLeft + originalBoxLeft / imageWidth * displayedWidth;
    final boxTop = imageTop + originalBoxTop / imageHeight * displayedHeight;
    final boxWidth = originalBoxWidth / imageWidth * displayedWidth;
    final boxHeight = originalBoxHeight / imageHeight * displayedHeight;
    final box = Rect.fromLTWH(boxLeft, boxTop, boxWidth, boxHeight);

    final borderPaint = Paint()
      ..color = const Color(0xFF00E676)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRect(box, borderPaint);

    final prediction = brandPrediction;
    if (prediction == null) return;
    final label =
        '${prediction.name} ${(prediction.confidence * 100).toStringAsFixed(0)}%';
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final labelWidth = textPainter.width + 10;
    final labelHeight = textPainter.height + 6;
    final labelLeft = box.left
        .clamp(0, math.max(0, size.width - labelWidth))
        .toDouble();
    final labelRect = Rect.fromLTWH(
      labelLeft,
      math.max(0, box.top - labelHeight).toDouble(),
      labelWidth,
      labelHeight,
    );
    canvas.drawRect(labelRect, Paint()..color = const Color(0xFF00A854));
    textPainter.paint(canvas, labelRect.topLeft + const Offset(5, 3));
  }

  @override
  bool shouldRepaint(covariant _DetectionPainter oldDelegate) => true;
}
