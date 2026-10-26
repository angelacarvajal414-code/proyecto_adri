import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HomeHero extends StatelessWidget {
  const HomeHero({
    super.key,
    required this.saludo,
    required this.onExplorar,
  });

  final String saludo;
  final VoidCallback onExplorar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            saludo,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 6),
          const Text(
            'Sabores del Rincón, listos para ti.',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Explora nuestro menú y encuentra tu próximo plato favorito.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onExplorar,
            style: AppTheme.primaryButtonStyle(height: 46),
            icon: const Icon(Icons.restaurant_menu),
            label: const Text('EXPLORAR MENÚ'),
          ),
        ],
      ),
    );
  }
}
