import 'package:flutter/material.dart';

import '../components/bottom_nav_cliente.dart';
import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/nav_cliente_actions.dart';
import '../components/pedido_card.dart';
import '../components/screen_header.dart';
import '../services/pedido_cliente_service.dart';
import '../services/pedido_estados.dart';
import '../theme/app_theme.dart';
import 'estado_pedido.dart';

class Pedidos extends StatefulWidget {
  const Pedidos({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<Pedidos> createState() => _PedidosState();
}

class _PedidosState extends State<Pedidos> {
  static const int _currentIndex = 3;
  late Future<List<Map<String, dynamic>>> _pedidos;

  @override
  void initState() {
    super.initState();
    _pedidos = PedidoClienteService.misPedidos();
  }

  void _recargar() {
    final f = PedidoClienteService.misPedidos();
    setState(() {
      _pedidos = f;
    });
  }

  String _fecha(dynamic v) {
    final s = v?.toString() ?? '';
    return s.length >= 10 ? s.substring(0, 10) : s;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'MIS PEDIDOS'),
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
                    return const EmptyView(message: 'Aún no tienes pedidos.');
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
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final p = list[i];
                        final mesa = p['mesas'] is Map
                            ? (p['mesas'] as Map)['numero']
                            : p['mesa'];
                        final estado = PedidoEstados.normalizar(
                          p['estado']?.toString(),
                        );
                        return PedidoCard(
                          id: p['id'],
                          estado: estado,
                          total: p['total'],
                          mesa: mesa,
                          fecha: _fecha(p['fecha'] ?? p['created_at']),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EstadoPedido(
                                  pedido: p,
                                  token: widget.token,
                                  usuario: widget.usuario,
                                ),
                              ),
                            ).then((_) => _recargar());
                          },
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
      bottomNavigationBar: BottomNavCliente(
        currentIndex: _currentIndex,
        onTap: (i) => navegarCliente(
          context,
          index: i,
          currentIndex: _currentIndex,
          token: widget.token,
          usuario: widget.usuario,
        ),
      ),
    );
  }
}
