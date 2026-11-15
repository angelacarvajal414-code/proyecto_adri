import 'dart:async';

import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/mensaje_app.dart';
import '../components/pedido_mesero_card.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/mesero_service.dart';
import '../services/pedido_estados.dart';
import '../services/realtime_service.dart';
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
  bool _soloAccion = true;
  final Set<String> _busy = {};
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    RealtimeService.instancia.conectar();
    _sub = RealtimeService.instancia.onPedido.listen((_) => _recargar());
    _pedidos = _cargar();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _cargar() async {
    if (_soloAccion) return MeseroService.pedidosParaMesero();
    return MeseroService.pedidosActivos();
  }

  Future<void> _recargar() async {
    final f = _cargar();
    if (mounted) setState(() => _pedidos = f);
    try {
      await f;
    } catch (_) {}
  }

  Future<void> _aplicar(Map p, String nuevoEstado) async {
    final id = p['id']?.toString() ?? '';
    if (id.isEmpty || _busy.contains(id)) return;
    setState(() => _busy.add(id));
    try {
      await MeseroService.cambiarEstadoPedido(p['id'], nuevoEstado);
      if (!mounted) return;
      mostrarMensajeApp(
        context,
        'Pedido #$id → ${PedidoEstados.etiqueta(nuevoEstado)}',
      );
      await _recargar();
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (_) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo actualizar.');
    } finally {
      if (mounted) setState(() => _busy.remove(id));
    }
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary,
      backgroundColor: const Color(0xFF3A3A3A),
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: selected ? AppColors.primary : Colors.white24,
      ),
      labelStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
    );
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
                  _chip(
                    label: 'Por atender',
                    selected: _soloAccion,
                    onTap: () async {
                      setState(() => _soloAccion = true);
                      await _recargar();
                    },
                  ),
                  const SizedBox(width: 8),
                  _chip(
                    label: 'En curso',
                    selected: !_soloAccion,
                    onTap: () async {
                      setState(() => _soloAccion = false);
                      await _recargar();
                    },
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
                      message: _soloAccion
                          ? 'No hay pedidos por atender.'
                          : 'No hay pedidos en curso.',
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: _recargar,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final p = list[i];
                        final estado = p['estado']?.toString() ?? 'Pendiente';
                        final mesa = p['mesas'] is Map
                            ? (p['mesas'] as Map)['numero']
                            : p['mesa'];
                        final id = p['id']?.toString() ?? '';
                        final acciones = _busy.contains(id)
                            ? <({String label, String estado})>[]
                            : PedidoEstados.accionesMesero(estado);
                        return PedidoMeseroCard(
                          id: p['id'],
                          estado: estado,
                          total: p['total'],
                          mesa: mesa,
                          acciones: acciones,
                          onAccion: (e) => _aplicar(p, e),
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
