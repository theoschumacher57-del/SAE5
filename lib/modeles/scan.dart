import 'marque.dart';

class Scan {
  final int id;
  final double? score;
  final double? scoreMarque;
  final String? imageUrl;
  final DateTime? date;
  final Marque? marque;

  const Scan({
    required this.id,
    this.score,
    this.scoreMarque,
    this.imageUrl,
    this.date,
    this.marque,
  });

  factory Scan.fromMap(Map<String, dynamic> map) {
    return Scan(
      id: map['id'] as int,
      score: (map['score'] as num?)?.toDouble(),
      scoreMarque: (map['score_marque'] as num?)?.toDouble(),
      imageUrl: map['image_url'] as String?,
      date: DateTime.tryParse(map['scanned_at'] ?? '')?.toLocal(),
      marque: map['marques'] == null ? null : Marque.fromMap(map['marques']),
    );
  }
}