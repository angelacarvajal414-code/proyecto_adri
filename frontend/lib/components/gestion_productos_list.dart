import 'package:flutter/material.dart';
import '../services/producto_venta_service.dart';
import '../theme/app_theme.dart';
import 'empty_view.dart';
import 'error_view.dart';
import 'loading_view.dart';
import 'producto_venta_tile.dart';

class GestionProductosList extends StatelessWidget {
  const GestionProductosList({
    super.key,
    required this.future,
    required this.filtrar,
    required this.categoriaId,
    required this.onRetry,
    required this.onEdit,
    required this.onToggle,
  });

  final Future<List<Map<String, dynamic>>> future;
  final List<Map<String, dynamic>> Function(List<Map<String, dynamic>>) filtrar;
  final int? categoriaId;
  final VoidCallback onRetry;
  final void Function(Map<String, dynamic>) onEdit;
  final void Function(Map<String, dynamic>, bool) onToggle;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const LoadingView();
        }
        if (snap.hasError) {
          return ErrorView(
            message: 'No se pudieron cargar los productos.',
            detail: '${snap.error}',
            onRetry: onRetry,
          );
        }
        final list = filtrar(snap.data ?? []);
        if (list.isEmpty) {
          return EmptyView(
            message: categoriaId == null
                ? 'No hay productos de venta.'
                : 'No hay productos en esta categoría.',
          );
        }
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            onRetry();
            try {
              await future;
            } catch (_) {}
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final item = list[i];
              return ProductoVentaTile(
                nombre: ProductoVentaService.nombre(item),
                precio: ProductoVentaService.precio(item),
                imagen: ProductoVentaService.imagen(item),
                stock: ProductoVentaService.stockDe(item),
                visible: ProductoVentaService.visibleEnMenu(item),
                onEdit: () => onEdit(item),
                onToggleVisible: (v) => onToggle(item, v),
              );
            },
          ),
        );
      },
    );
  }
}
