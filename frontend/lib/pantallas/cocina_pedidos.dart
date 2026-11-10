import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/pedido_card.dart';
import '../components/screen_header.dart';
import '../services/cocina_service.dart';
import '../services/pedido_estados.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'cocina_pedido_detalle.dart';
import 'iniciosesion.dart';
import 'perfil_cocina.dart';

class CocinaPedidos extends StatefulWidget {
  const CocinaPedidos({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<CocinaPedidos> createState() => _CocinaPedidosState();
}

class _CocinaPedidosState extends State<CocinaPedidos> {
  late Future<List<Map<String, dynamic>>> _pedidos;

  @override
  void initState() {
    super.initState();
    _pedidos = CocinaService.cola();
  }

  void _recargar() {
    final f = CocinaService.cola();
    setState(() => _pedidos = f);
  }

  Future<void> _abrirDetalle(Map<String, dynamic> p) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CocinaPedidoDetalle(
          pedidoId: p['id'],
          pedidoInicial: p,
        ),
      ),
    );
    if (ok == true) _recargar();
  }

  String _etiquetaEstado(String? estado) {
    final n = PedidoEstados.normalizar(estado);
    if (n == PedidoEstados.preparando) {
      return 'En preparación';
    }
    return n;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'COCINA · EN PRODUCCIÓN',
              trailing: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PerfilCocina(
                        token: widget.token,
                        usuario: widget.usuario,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.person, color: Colors.white70),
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
                    return const EmptyView(
                      message: 'No hay pedidos en cocina.',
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
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final p = list[i];
                        return PedidoCard(
                          id: p['id'],
                          estado: _etiquetaEstado(p['estado']?.toString()),
                          total: p['total'],
                          mesa: CocinaService.mesaDe(p),
                          actions: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => _abrirDetalle(p),
                              style: AppTheme.primaryButtonStyle(height: 40),
                              child: const Text(
                                'DETALLE PEDIDO',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            TextButton(
              onPressed: () {
                SessionService.instancia.clear();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const Iniciosesion()),
                  (_) => false,
                );
              },
              child: const Text(
                'Cerrar sesión',
                style: TextStyle(
                  color: Colors.white70,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
