import 'package:flutter/material.dart';
import '../app/couleurs.dart';
import '../outils/outils.dart';
import '../app/traductions.dart';

InputDecoration decorationChamp(BuildContext context, {String? hintText, String? errorText}) {
  final bordureNormale = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: errorText != null ? Colors.red : Colors.grey.shade300),
  );

  return InputDecoration(
    hintText: hintText,
    errorText: errorText,
    filled: true,
    fillColor: context.estSombre ? Couleurs.carteSombre : Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: bordureNormale,
    enabledBorder: bordureNormale,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(
        color: errorText != null ? Colors.red : Couleurs.indigo,
        width: 2,
      ),
    ),
  );
}

class EtiquetteChamp extends StatelessWidget {
  final String texte;

  const EtiquetteChamp(this.texte, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        texte,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: context.estSombre ? Colors.white70 : Colors.black54,
        ),
      ),
    );
  }
}

class ChampFormulaire extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? errorText;
  final bool obscureText;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  const ChampFormulaire({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EtiquetteChamp(label),
        TextField(
          controller: controller,
          obscureText: obscureText,
          enabled: enabled,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          decoration: decorationChamp(context, hintText: hintText, errorText: errorText),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class ChampDate extends StatelessWidget {
  final String label;
  final DateTime? date;
  final String? errorText;
  final ValueChanged<DateTime> onChanged;

  const ChampDate({
    super.key,
    required this.label,
    required this.date,
    required this.onChanged,
    this.errorText,
  });

  Future<void> _ouvrirCalendrier(BuildContext context) async {
    final aujourdhui = DateTime.now();
    final choix = await showDatePicker(
      context: context,
      initialDate: date ?? DateTime(aujourdhui.year - 20),
      firstDate: DateTime(1900),
      lastDate: aujourdhui,
      helpText: label,
      cancelText: tr(context, 'annuler'),
      confirmText: tr(context, 'valider'),
    );
    if (choix != null) onChanged(choix);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EtiquetteChamp(label),
        InkWell(
          onTap: () => _ouvrirCalendrier(context),
          borderRadius: BorderRadius.circular(10),
          child: InputDecorator(
            decoration: decorationChamp(context, errorText: errorText).copyWith(
              suffixIcon: const Icon(Icons.calendar_today, size: 20),
            ),
            child: Text(
              date == null ? tr(context, 'format_date') : date!.formatAffichage,
              style: TextStyle(
                fontSize: 16,
                color: date == null
                    ? Colors.grey[600]
                    : (context.estSombre ? Colors.white : Colors.black87),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}