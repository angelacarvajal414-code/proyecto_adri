import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProductoVentaTile extends StatelessWidget {
  const ProductoVentaTile({
    super.key,
    required this.nombre,
    required this.precio,
    required this.visible,
    this.imagen,
    this.stock,
    required this.onEdit,
    required this.onToggleVisible,
  });

  final String nombre;
  final String precio;
  final bool visible;
  final String? imagen;
  final int? stock;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggleVisible;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 52,
              height: 52,
              child: imagen != null && imagen!.isNotEmpty
                  ? Image.network(imagen!, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder())
                  : _placeholder(),
            ),
          ),
          const SizedBox(width: 12),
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
                  '$precio · Stock ${stock ?? 0}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Text(
                  visible ? 'Visible en menú' : 'Oculto en menú',
                  style: TextStyle(
                    color: visible ? Colors.greenAccent : Colors.orangeAccent,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: visible,
            activeThumbColor: AppColors.primary,
            onChanged: onToggleVisible,
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
        color: const Color(0xFF2A2A2A),
        child: const Icon(Icons.restaurant, color: Colors.white38),
      );
}
