import 'package:flutter/material.dart';

import '../services/categoria_service.dart';
import '../theme/app_theme.dart';

class CategoriaInsumoDropdown extends StatelessWidget {
  const CategoriaInsumoDropdown({
    super.key,
    required this.categorias,
    required this.loading,
    required this.value,
    required this.onChanged,
  });

  final List<Map<String, dynamic>> categorias;
  final bool loading;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Categoría',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          if (loading)
            const LinearProgressIndicator()
          else if (categorias.isEmpty)
            const Text(
              'No hay categorías de insumos. Créalas en Gestión de categorías.',
              style: TextStyle(color: Colors.orangeAccent, fontSize: 12),
            )
          else
            DropdownButtonFormField<int>(
              value: value,
              dropdownColor: AppColors.cardDark,
              decoration: AppTheme.redInput(hint: 'Selecciona categoría'),
              style: const TextStyle(color: Colors.white),
              items: [
                for (final c in categorias)
                  if (CategoriaService.idDe(c) != null)
                    DropdownMenuItem(
                      value: CategoriaService.idDe(c),
                      child: Text(CategoriaService.nombreDe(c)),
                    ),
              ],
              onChanged: onChanged,
              validator: (v) => v == null ? 'Selecciona una categoría.' : null,
            ),
        ],
      ),
    );
  }
}
