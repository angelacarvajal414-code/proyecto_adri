import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProductoVentaFormFields extends StatelessWidget {
  const ProductoVentaFormFields({
    super.key,
    required this.nombre,
    required this.precio,
    required this.descripcion,
    required this.stock,
  });

  final TextEditingController nombre;
  final TextEditingController precio;
  final TextEditingController descripcion;
  final TextEditingController stock;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _campo('Nombre', nombre),
        _campo('Precio', precio, tipo: TextInputType.number),
        _campo('Descripción', descripcion, maxLines: 3),
        _campo('Stock', stock, tipo: TextInputType.number),
      ],
    );
  }

  Widget _campo(
    String label,
    TextEditingController c, {
    TextInputType tipo = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            keyboardType: tipo,
            maxLines: maxLines,
            style: const TextStyle(color: Colors.white),
            decoration: AppTheme.redInput(),
          ),
        ],
      ),
    );
  }
}
