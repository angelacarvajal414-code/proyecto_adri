import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'producto_imagen.dart';

class GestionMenuItemCard extends StatelessWidget {
  const GestionMenuItemCard({
    super.key,
    required this.nombre,
    required this.precio,
    required this.imagen,
    required this.onEdit,
    required this.onDelete,
  });

  final String nombre;
  final String precio;
  final String? imagen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
          productoImagen(
            imagen,
            nombre,
            width: 56,
            height: 56,
            borderRadius: BorderRadius.circular(10),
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
                  precio,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Quitar del menú',
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: onDelete,
          ),
          IconButton(
            tooltip: 'Editar producto',
            icon: const Icon(Icons.edit, color: Colors.white70),
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}
