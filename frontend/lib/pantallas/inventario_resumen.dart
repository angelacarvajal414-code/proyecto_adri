import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/inventario_item_tile.dart';
import '../components/loading_view.dart';
import '../components/screen_header.dart';
import '../services/producto_admin_service.dart';
import '../theme/app_theme.dart';
import 'stock_actualizar.dart';

class InventarioResumen extends StatefulWidget {
  const InventarioResumen({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<InventarioResumen> createState() => _InventarioResumenState();
}

class _InventarioResumenState extends State<InventarioResumen> {
  late Future<List<Map<String, dynamic>>> _productos;

  @override
  void initState() {
    super.initState();
    _productos = ProductoAdminService.listar();
  }

  void _recargar() =>
      setState(() => _productos = ProductoAdminService.listar());

  int _stock(Map p) => int.tryParse(p['stock']?.toString() ?? '') ?? 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'INVENTARIO', showBack: true),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _productos,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudo cargar el inventario.',
                      detail: '${snap.error}',
                      onRetry: _recargar,
                    );
                  }
                  final list = snap.data ?? [];
                  final bajos = list.where((p) => _stock(p) <= 5).length;
                  if (list.isEmpty) {
                    return const EmptyView(message: 'Sin productos.');
                  }
                  return Column(
                    children: [
                      if (bajos > 0)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.orangeAccent),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'ALERTA · $bajos producto(s) con stock bajo (≤5)',
                            style: const TextStyle(color: Colors.orangeAccent),
                          ),
                        ),
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: () async => _recargar(),
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: list.length,
                            itemBuilder: (_, i) {
                              final p = list[i];
                              return InventarioItemTile(
                                nombre: p['nombre']?.toString() ?? '—',
                                stock: _stock(p),
                                onActualizar: () async {
                                  final ok = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => StockActualizar(
                                        producto: p,
                                        token: widget.token,
                                      ),
                                    ),
                                  );
                                  if (ok == true) _recargar();
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
