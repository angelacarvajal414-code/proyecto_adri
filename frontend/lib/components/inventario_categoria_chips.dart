import 'package:flutter/material.dart';
import '../services/categoria_service.dart';
import '../theme/app_theme.dart';

/// Fila horizontal de categorías (tabla categorias).
class InventarioCategoriaChips extends StatelessWidget {
  const InventarioCategoriaChips({
    super.key,
    required this.categorias,
    required this.selectedId,
    required this.onSelected,
    this.loading = false,
  });

  final List<Map<String, dynamic>> categorias;
  final int? selectedId;
  final ValueChanged<int?> onSelected;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }
    if (categorias.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Text(
            'CATEGORÍAS',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: categorias.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              if (i == 0) {
                return _chip(
                  label: 'Todas',
                  selected: selectedId == null,
                  onTap: () => onSelected(null),
                );
              }
              final c = categorias[i - 1];
              final id = CategoriaService.idDe(c);
              final nombre = CategoriaService.nombreDe(c);
              return _chip(
                label: nombre,
                selected: selectedId != null && selectedId == id,
                onTap: () => onSelected(id),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : Colors.white70,
          fontSize: 12,
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.cardDark,
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.cardBorder,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
