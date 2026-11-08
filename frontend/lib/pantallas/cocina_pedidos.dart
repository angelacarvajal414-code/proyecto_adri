import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/mensaje_app.dart';
import '../components/pedido_card.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/cocina_service.dart';
import '../services/pedido_estados.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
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
  final Set<String> _actualizando = {};

  @override
  void initState() {
    super.initState();
    _pedidos = CocinaService.cola();
  }

  void _recargar() {
    final f = CocinaService.cola();
    setState(() {
      _pedidos = f;
    });
  }

  Future<void> _marcarListo(Map<String, dynamic> pedido) async {
    final id = pedido['id']?.toString();
    final siguiente = CocinaService.siguiente(
      pedido['estado']?.toString() ?? PedidoEstados.preparando,
    );
    if (id == null || siguiente == null || _actualizando.contains(id)) return;
    setState(() => _actualizando.add(id));
    try {
      await CocinaService.avanzarEstado(id, siguiente);
      if (!mounted) return;
      _recargar();
      mostrarMensajeApp(context, 'Pedido #$id → $siguiente');
    } on ApiException catch (e) {
      if (mounted) {
        _recargar();
        mostrarMensajeApp(context, e.message);
      }
    } catch (_) {
      if (mounted) {
        _recargar();
        mostrarMensajeApp(context, 'No se pudo actualizar el pedido.');
      }
    } finally {
      if (mounted) setState(() => _actualizando.remove(id));
    }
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
                      message: 'No hay pedidos en producción.',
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
                        final id = p['id']?.toString() ?? '';
                        final estado =
                            p['estado']?.toString() ?? PedidoEstados.preparando;
                        final actualizando = _actualizando.contains(id);
                        return PedidoCard(
                          id: p['id'],
                          estado: estado,
                          total: p['total'],
                          mesa: CocinaService.mesaDe(p),
                          actions: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed:
                                  actualizando ? null : () => _marcarListo(p),
                              style: AppTheme.primaryButtonStyle(height: 40),
                              child: Text(
                                actualizando
                                    ? 'ACTUALIZANDO...'
                                    : 'MARCAR LISTO',
                                style: const TextStyle(fontSize: 12),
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
