import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class InventarioItemTile extends StatelessWidget {
  const InventarioItemTile({
    super.key,
    required this.nombre,
    required this.stock,
    required this.onActualizar,
    this.umbralBajo = 5,
  });

  final String nombre;
  final int stock;
  final VoidCallback onActualizar;
  final int umbralBajo;

  @override
  Widget build(BuildContext context) {
    final bajo = stock <= umbralBajo;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: bajo ? Colors.orangeAccent : AppColors.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Stock: $stock',
                  style: TextStyle(
                    color: bajo ? Colors.orangeAccent : Colors.green,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onActualizar,
            child: const Text(
              'Actualizar',
              style: TextStyle(
                color: Colors.white,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
