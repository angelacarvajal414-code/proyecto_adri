import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HomeDestacados extends StatelessWidget {
  const HomeDestacados({super.key, required this.platos});

  final List<(String, String)> platos;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: platos.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final plato = platos[index];
          return ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            child: Stack(
              alignment: Alignment.bottomLeft,
              children: [
                Image.asset(
                  plato.$2,
                  width: 220,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 220,
                    height: 150,
                    color: AppColors.cardDark,
                    child: const Icon(Icons.restaurant, color: Colors.white54),
                  ),
                ),
                Container(
                  width: 220,
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black87],
                    ),
                  ),
                  child: Text(
                    plato.$1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
