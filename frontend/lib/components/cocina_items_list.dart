import 'package:flutter/material.dart';
import '../services/cocina_service.dart';
import '../theme/app_theme.dart';

class CocinaItemsList extends StatelessWidget {
  const CocinaItemsList({super.key, required this.items});
  final List<Map<String, dynamic>> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Text(
        'Sin detalle de productos. Actualiza o revisa el backend.',
        style: TextStyle(color: Colors.white54),
      );
    }
    return Column(
      children: items.map((it) {
        final cant = CocinaService.cantidadItem(it);
        final nom = CocinaService.nombreItem(it);
        final ads = CocinaService.adicionalesLabel(it);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$cant × $nom',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              if (ads != null)
                Text(
                  'Adicionales: $ads',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
