import 'package:flutter/material.dart';
import '../services/producto_admin_service.dart';
import '../theme/app_theme.dart';
import 'empty_view.dart';
import 'error_view.dart';
import 'inventario_grid.dart';
import 'loading_view.dart';

class InventarioResumenBody extends StatelessWidget {
  const InventarioResumenBody({
    super.key,
    required this.future,
    required this.filtrar,
    required this.onRetry,
    required this.onActualizar,
    required this.onEliminar,
  });

  final Future<List<Map<String, dynamic>>> future;
  final List<Map<String, dynamic>> Function(List<Map<String, dynamic>>) filtrar;
  final Future<void> Function() onRetry;
  final void Function(Map<String, dynamic>) onActualizar;
  final void Function(Map<String, dynamic>) onEliminar;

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
            message: 'No se pudo cargar el inventario.',
            detail: '${snap.error}',
            onRetry: onRetry,
          );
        }
        final all = snap.data ?? [];
        if (all.isEmpty) {
          return const EmptyView(message: 'No hay insumos de inventario.');
        }
        final bajos = all.where(ProductoAdminService.stockBajo).length;
        final list = filtrar(all);
        return Column(
          children: [
            if (bajos > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Text(
                  'ALERTA · $bajos artículo(s) en mínimo de stock',
                  style: const TextStyle(
                    color: Colors.orangeAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            Expanded(
              child: InventarioGrid(
                productos: list,
                onRefresh: onRetry,
                onActualizar: onActualizar,
                onEliminar: onEliminar,
              ),
            ),
          ],
        );
      },
    );
  }
}
