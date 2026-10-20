import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'producto_imagen.dart';

class ProductoDetalleHeader extends StatelessWidget {
  const ProductoDetalleHeader({
    super.key,
    required this.nombre,
    required this.precio,
    required this.descripcion,
    required this.imagen,
    required this.disponible,
    required this.stock,
  });

  final String nombre;
  final String precio;
  final String descripcion;
  final String? imagen;
  final bool disponible;
  final int stock;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: productoImagen(imagen, nombre),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          nombre,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(precio, style: const TextStyle(color: Colors.white70, fontSize: 16)),
        const SizedBox(height: 4),
        Text(
          disponible ? 'Disponible · Stock: $stock' : 'Agotado',
          style: TextStyle(
            color: disponible ? AppColors.available : Colors.redAccent,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (descripcion.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(descripcion, style: const TextStyle(color: Colors.white70)),
        ],
      ],
    );
  }
}
