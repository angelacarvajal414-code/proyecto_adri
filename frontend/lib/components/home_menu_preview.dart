import 'package:flutter/material.dart';

import '../services/menu_cliente_service.dart';
import '../theme/app_theme.dart';
import 'empty_view.dart';
import 'error_view.dart';
import 'loading_view.dart';
import 'menu_product_card.dart';

class HomeMenuPreview extends StatelessWidget {
  const HomeMenuPreview({
    super.key,
    required this.menu,
    required this.busqueda,
    required this.onRetry,
    required this.onTapItem,
    required this.onPedir,
  });

  final Future<List<Map<String, dynamic>>> menu;
  final String busqueda;
  final VoidCallback onRetry;
  final void Function(Map<String, dynamic> item) onTapItem;
  final void Function(Map<String, dynamic> item) onPedir;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: menu,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 180, child: LoadingView());
        }
        if (snap.hasError) {
          return ErrorView(
            message: 'No se pudo cargar el menú.',
            detail: '${snap.error}',
            onRetry: onRetry,
          );
        }
        final q = busqueda.toLowerCase();
        final platos = (snap.data ?? [])
            .where((item) =>
                MenuClienteService.nombre(item).toLowerCase().contains(q))
            .take(6)
            .toList();
        if (platos.isEmpty) {
          return EmptyView(
            message: busqueda.isEmpty
                ? 'No hay productos disponibles por ahora.'
                : 'No encontramos platos con ese nombre.',
          );
        }
        return SizedBox(
          height: 255,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: platos.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final item = platos[i];
              return SizedBox(
                width: 175,
                child: MenuProductCard(
                  nombre: MenuClienteService.nombre(item),
                  precio: MenuClienteService.precioLabel(item),
                  disponible: MenuClienteService.disponible(item),
                  imagen: MenuClienteService.imagen(item),
                  onTap: () => onTapItem(item),
                  onPedir: () => onPedir(item),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
