import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AdicionalTile extends StatelessWidget {
  const AdicionalTile({
    super.key,
    required this.nombre,
    required this.precio,
    required this.cantidad,
    required this.onIncrement,
    required this.onDecrement,
  });

  final String nombre;
  final double precio;
  final int cantidad;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: cantidad > 0 ? AppColors.primary : AppColors.cardBorder,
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
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '+\$${precio.toStringAsFixed(0)}',
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onDecrement,
            child: const Icon(Icons.remove_circle_outline, color: Colors.white70),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '$cantidad',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          InkWell(
            onTap: onIncrement,
            child: const Icon(Icons.add_circle_outline, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
