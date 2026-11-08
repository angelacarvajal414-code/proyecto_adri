import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/mensaje_app.dart';
import '../components/pedido_admin_tile.dart';
import '../components/pedidos_estado_chips.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/pedido_admin_service.dart';
import '../services/pedido_estados.dart';
import '../theme/app_theme.dart';

class PedidosResumen extends StatefulWidget {
  const PedidosResumen({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<PedidosResumen> createState() => _PedidosResumenState();
}

class _PedidosResumenState extends State<PedidosResumen> {
  late Future<List<Map<String, dynamic>>> _pedidos;
  String? _filtroEstado; // null = Todos

  @override
  void initState() {
    super.initState();
    _pedidos = PedidoAdminService.listarTodos();
  }

  void _recargar() {
    final f = PedidoAdminService.listarTodos();
    setState(() {
      _pedidos = f;
    });
  }

  List<Map<String, dynamic>> _filtrar(List<Map<String, dynamic>> list) {
    if (_filtroEstado == null) return list;
    return list
        .where(
          (p) =>
              PedidoEstados.normalizar(p['estado']?.toString()) ==
              _filtroEstado,
        )
        .toList();
  }

  Future<void> _cambiarEstado(Map p, String estado) async {
    try {
      await PedidoAdminService.cambiarEstado(p['id'], estado);
      if (!mounted) return;
      mostrarMensajeApp(context, 'Estado → $estado');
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
            const ScreenHeader(title: 'TODOS LOS PEDIDOS', showBack: true),
            PedidosEstadoChips(
              selected: _filtroEstado,
              onSelected: (v) => setState(() => _filtroEstado = v),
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
                  final filtrados = _filtrar(snap.data ?? []);
                  if (filtrados.isEmpty) {
                    return EmptyView(
                      message: _filtroEstado == null
                          ? 'Sin pedidos.'
                          : 'No hay pedidos en “$_filtroEstado”.',
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      _recargar();
                      try {
                        await _pedidos;
                      } catch (_) {}
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtrados.length,
                      itemBuilder: (_, i) {
                        final p = filtrados[i];
                        return PedidoAdminTile(
                          pedido: p,
                          onAvanzar: (s) => _cambiarEstado(p, s),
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
