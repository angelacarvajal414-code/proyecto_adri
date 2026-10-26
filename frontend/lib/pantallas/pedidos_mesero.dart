import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/mensaje_app.dart';
import '../components/pedido_mesero_card.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/mesero_service.dart';
import '../theme/app_theme.dart';

class PedidosMesero extends StatefulWidget {
  const PedidosMesero({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<PedidosMesero> createState() => _PedidosMeseroState();
}

class _PedidosMeseroState extends State<PedidosMesero> {
  late Future<List<Map<String, dynamic>>> _pedidos;
  bool _soloActivos = true;

  @override
  void initState() {
    super.initState();
    _pedidos = _cargar();
  }

  Future<List<Map<String, dynamic>>> _cargar() async {
    if (_soloActivos) return MeseroService.pedidosActivos();
    return MeseroService.listarPedidos();
  }

  void _recargar() => setState(() => _pedidos = _cargar());

  Future<void> _avanzar(Map p, String siguiente) async {
    try {
      await MeseroService.cambiarEstadoPedido(p['id'], siguiente);
      if (!mounted) return;
      mostrarMensajeApp(context, 'Pedido #${p['id']} → $siguiente');
      _recargar();
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (_) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo actualizar.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'PEDIDOS MESERO', showBack: true),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Activos'),
                    selected: _soloActivos,
                    onSelected: (_) {
                      setState(() {
                        _soloActivos = true;
                        _pedidos = _cargar();
                      });
                    },
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: _soloActivos ? Colors.white : Colors.white70,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Todos'),
                    selected: !_soloActivos,
                    onSelected: (_) {
                      setState(() {
                        _soloActivos = false;
                        _pedidos = _cargar();
                      });
                    },
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: !_soloActivos ? Colors.white : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _pedidos,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudieron cargar los pedidos.',
                      detail: '${snap.error}',
                      onRetry: _recargar,
                    );
                  }
                  final list = snap.data ?? [];
                  if (list.isEmpty) {
                    return EmptyView(
                      message: _soloActivos
                          ? 'No hay pedidos activos.'
                          : 'Sin pedidos.',
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async => _recargar(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final p = list[i];
                        final estado = p['estado']?.toString() ?? '—';
                        final siguiente =
                            MeseroService.siguienteEstadoPedido(estado);
                        final mesa = p['mesas'] is Map
                            ? (p['mesas'] as Map)['numero']
                            : p['mesa'];
                        return PedidoMeseroCard(
                          id: p['id'],
                          estado: estado,
                          total: p['total'],
                          mesa: mesa,
                          siguiente: siguiente,
                          onAvanzar: siguiente == null
                              ? null
                              : () => _avanzar(p, siguiente),
                        );
                      },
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
