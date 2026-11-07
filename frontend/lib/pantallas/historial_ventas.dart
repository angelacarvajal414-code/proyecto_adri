import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/screen_header.dart';
import '../components/venta_pedido_tile.dart';
import '../components/ventas_date_filters.dart';
import '../components/ventas_top5.dart';
import '../services/pedido_admin_service.dart';
import '../theme/app_theme.dart';

class HistorialVentas extends StatefulWidget {
  const HistorialVentas({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<HistorialVentas> createState() => _HistorialVentasState();
}

class _HistorialVentasState extends State<HistorialVentas> {
  int? _anio;
  int? _mes;
  int? _dia;
  late Future<({List<Map<String, dynamic>> pedidos, double total})> _data;

  @override
  void initState() {
    super.initState();
    _data = _cargar();
  }

  Future<({List<Map<String, dynamic>> pedidos, double total})> _cargar() {
    return PedidoAdminService.historialVentas(
      anio: _anio,
      mes: _mes,
      dia: _dia,
    );
  }

  void _aplicarFiltro(int? anio, int? mes, int? dia) {
    setState(() {
      _anio = anio;
      _mes = mes;
      _dia = dia;
      _data = _cargar();
    });
  }

  void _recargar() => setState(() => _data = _cargar());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'HISTORIAL DE VENTAS', showBack: true),
            Expanded(
              child: FutureBuilder(
                future: _data,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudo cargar el historial.',
                      detail: '${snap.error}',
                      onRetry: _recargar,
                    );
                  }
                  final list = snap.data?.pedidos ?? [];
                  final total = snap.data?.total ?? 0;
                  final top5 = PedidoAdminService.top5Productos(list);

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async => _recargar(),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        VentasDateFilters(
                          anio: _anio,
                          mes: _mes,
                          dia: _dia,
                          onChanged: _aplicarFiltro,
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.primaryDark, AppColors.primary],
                            ),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusCard),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'TOTAL VENTAS (entregados)',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '\$${total.toStringAsFixed(0)} COP',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${list.length} pedido${list.length == 1 ? '' : 's'}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        VentasTop5(items: top5),
                        const SizedBox(height: 16),
                        const Text(
                          'PEDIDOS ENTREGADOS',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (list.isEmpty)
                          const EmptyView(
                            message: 'Sin ventas en este periodo.',
                          )
                        else
                          ...list.map((p) {
                            final fecha = p['fecha']?.toString() ??
                                p['created_at']?.toString() ??
                                '';
                            return VentaPedidoTile(
                              id: p['id'],
                              fecha: fecha,
                              total: p['total'],
                            );
                          }),
                      ],
                    ),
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
