import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class InventarioFormFields extends StatelessWidget {
  const InventarioFormFields({
    super.key,
    required this.nombre,
    required this.descripcion,
    required this.stock,
    required this.stockMinimo,
    required this.validarCantidad,
  });

  final TextEditingController nombre;
  final TextEditingController descripcion;
  final TextEditingController stock;
  final TextEditingController stockMinimo;
  final String? Function(String?) validarCantidad;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _campo(
          label: 'Nombre',
          controller: nombre,
          validator: (v) =>
              v == null || v.trim().isEmpty ? 'Obligatorio.' : null,
        ),
        _campo(label: 'Descripción (opcional)', controller: descripcion, maxLines: 3),
        _campo(
          label: 'Cantidad actual',
          controller: stock,
          keyboardType: TextInputType.number,
          validator: validarCantidad,
        ),
        _campo(
          label: 'Avisar cuando queden',
          controller: stockMinimo,
          keyboardType: TextInputType.number,
          validator: validarCantidad,
        ),
      ],
    );
  }

  Widget _campo({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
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
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            validator: validator,
            style: const TextStyle(color: Colors.white),
            decoration: AppTheme.redInput(),
          ),
        ],
      ),
    );
  }
}
