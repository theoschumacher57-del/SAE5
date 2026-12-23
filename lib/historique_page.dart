import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'traductions.dart';

class HistoriquePage extends StatefulWidget{
  const HistoriquePage({super.key});

  @override 
  State<HistoriquePage> createState() => _HistoriquePageState();
}

class _HistoriquePageState extends State<HistoriquePage>{
  final _supabase = Supabase.instance.client;
  bool _chargement = true;
  List<Map<String, dynamic>> _scans = [];

  @override
  void initState(){
    super.initState();
    _chargerScan();
  }

  Future<void> _chargerScan() async{
    final user = _supabase.auth.currentUser;
    if (user == null) {
      _chargement = false;
      return;
    }
    try {
      final data = await _supabase
        .from('history')
        .select('*, marques(*)')
        .eq('user_id', user.id)
        .order('scanned_at', ascending: false);
      if (!mounted) return;
      setState(() {
        _scans = data;
        _chargement = false;
      });
    }catch(e){
      debugPrint('Erreur chargement historique : $e');
      if(!mounted) return;
      setState(() => _chargement = false);
    }
  }

  // Supprime un scan : la ligne dans la base, puis sa photo
  Future<void> _supprimerScan(Map<String, dynamic> scan) async {
    try {
      // 1. Supprimer la ligne dans la table history
      final supprimees = await _supabase
          .from('history')
          .delete()
          .eq('id', scan['id'])
          .select();
      if (supprimees.isEmpty) {
        throw Exception('aucune ligne supprimée');
      }

      // 2. Supprimer la photo dans le stockage
      final imageUrl = scan['image_url'] as String?;
      if (imageUrl != null) {
        final chemin = imageUrl.split('/scans/').last;
        await _supabase.storage.from('scans').remove([chemin]);
      }

      // 3. Retirer le scan de la liste affichée
      if (!mounted) return;
      setState(() {
        _scans.removeWhere((s) => s['id'] == scan['id']);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(context, 'scan_supprime')),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${tr(context, 'erreur_suppression')} : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Demande confirmation, puis supprime le scan si l'utilisateur accepte
  Future<void> _confirmerSuppression(Map<String, dynamic> scan) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, 'supprimer_scan_titre')),
        content: Text(tr(context, 'supprimer_scan_texte')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr(context, 'annuler')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(tr(context, 'supprimer')),
          ),
        ],
      ),
    );

    if (confirme == true) {
      await _supprimerScan(scan);
    }
  }

  //Arrondis le score de confiance 
  String _formatScore(dynamic score){
    if (score == null) return tr(context, 'aucune');
    return '${((score as num)*100).toStringAsFixed(1)} %';
  }

  String _formatDate(String? texte){
    if (texte == null) return '';
    final date = DateTime.tryParse(texte)?.toLocal();
    if(date == null) return '';
    String deux(int n) => n.toString().padLeft(2, '0');
    return '${deux(date.day)}/${deux(date.month)}/${date.year} ${deux(date.hour)}:${deux(date.minute)}';
  }

  // Carré gris affiché quand il n'y a pas d'image
  Widget _imageVide(IconData icone){
    return Container(
      width: 60,
      height: 60,
      color: const Color(0xFF2D3748),
      child: Icon(icone, color: Colors.white),
    );
  }

    // Une ligne "titre ... 89.5 %" suivie d'une barre de progression
  Widget _barreConfiance(String titre, dynamic score, bool estSombre) {
    final valeur = score == null ? 0.0 : (score as num).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                titre,
                style: TextStyle(fontSize: 13, color: estSombre ? Colors.white70 : Colors.black54),
              ),
            ),
            Text(
              _formatScore(score),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: estSombre ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: valeur,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
          backgroundColor: estSombre ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          color: const Color(0xFF6C63FF),
        ),
      ],
    );
  }

    // Une petite case avec une icône, un titre et une valeur
  Widget _caseInfo(IconData icone, String titre, String valeur, bool estSombre) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: estSombre ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icone, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(titre, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              valeur,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: estSombre ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

    // Ouvre le panneau de détail d'un scan
  void _afficherDetail(Map<String, dynamic> scan) {
    final marque = scan['marques'] as Map<String, dynamic>?;
    final imageUrl = scan['image_url'] as String?;
    final estSombre = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 400),
      backgroundColor: estSombre ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // La poignée
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // La photo du scan
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: imageUrl == null
                    ? Container(
                        height: 180,
                        width: double.infinity,
                        color: const Color(0xFF2D3748),
                        child: const Icon(Icons.watch, color: Colors.white, size: 48),
                      )
                    : Image.network(
                        imageUrl,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
              ),
              const SizedBox(height: 16),

              // Le nom de la marque et le badge
              Row(
                children: [
                  Expanded(
                    child: Text(
                      marque == null ? tr(context, 'marque_non_identifiee') : marque['nom'],
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: estSombre ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                  if (marque != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tr(context, 'marque_reconnue'),
                        style: const TextStyle(fontSize: 12, color: Color(0xFF6C63FF)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),

              // La date du scan
              Text(
                '${tr(context, 'scanne_le')} ${_formatDate(scan['scanned_at'])}',
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 16),

              // Provisoire : remplacé par les barres à l'étape 3c
              // Les deux barres de confiance
              _barreConfiance(tr(context, 'confiance_montre'), scan['score'], estSombre),
              const SizedBox(height: 12),
              _barreConfiance(tr(context, 'confiance_marque'), scan['score_marque'], estSombre),

              // Les informations sur la marque (seulement si elle est reconnue)
              if (marque != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    _caseInfo(
                      Icons.sell_outlined,
                      tr(context, 'prix_indicatif'),
                      '${marque['prix_min']} € – ${marque['prix_max']} €',
                      estSombre,
                    ),
                    const SizedBox(width: 8),
                    _caseInfo(
                      Icons.calendar_today_outlined,
                      tr(context, 'creation'),
                      '${marque['annee_creation']} · ${marque['pays']}',
                      estSombre,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),

              // Le bouton Fermer
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    tr(context, 'fermer'),
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),

               const SizedBox(height: 8),

              // Le bouton Supprimer
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _confirmerSuppression(scan);
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: Text(tr(context, 'supprimer')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context){
    final estSombre = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: estSombre ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text(
          tr(context, 'historique'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: _chargement
        ? const Center(child: CircularProgressIndicator())
        : _scans.isEmpty
          ? Center(
            child: Text(
              tr(context, 'historique_vide'),
              style: TextStyle(color: estSombre ? Colors.white70 : Colors.black54),
            ),
          )
          : ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _scans.length,
            itemBuilder: (context, index){
              final scan = _scans[index];
              final imageUrl = scan['image_url'] as String?;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: estSombre ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(8),
                    child: imageUrl == null
                      ? _imageVide(Icons.watch)
                      : Image.network(
                        imageUrl,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack)=>
                          _imageVide(Icons.broken_image),
                      ),
                  ),
                  title: Text(
                    scan['score'] == null
                      ? tr(context, 'aucune_detection')
                      : tr(context, 'montre_detectee'),
                  ),
                  subtitle: Text('${tr(context, 'confiance')} : ${_formatScore(scan['score'])}\n${_formatDate(scan['scanned_at'])}'),
                  isThreeLine: true,
                  onTap: () => _afficherDetail(scan),
                ),
              );
            },
          )
        ),
      ),
    );
  }
}

