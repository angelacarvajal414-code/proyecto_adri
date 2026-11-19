import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'inventario_producto_card.dart';

class InventarioGrid extends StatelessWidget {
  const InventarioGrid({
    super.key,
    required this.productos,
    required this.onRefresh,
    required this.onActualizar,
    required this.onEliminar,
  });

  final List<Map<String, dynamic>> productos;
  final Future<void> Function() onRefresh;
  final void Function(Map<String, dynamic> producto) onActualizar;
  final void Function(Map<String, dynamic> producto) onEliminar;

  @override
  Widget build(BuildContext context) {
    if (productos.isEmpty) {
      return const Center(
        child: Text(
          'No hay artículos para este filtro',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: productos.length,
        itemBuilder: (context, i) {
          final p = productos[i];
          return InventarioProductoCard(
            producto: p,
            onActualizar: () => onActualizar(p),
            onEliminar: () => onEliminar(p),
          );
        },
      ),
    );
  }
}
