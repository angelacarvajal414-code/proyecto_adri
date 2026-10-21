import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/pedido_card.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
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
    _pedidos = _cargar();
  }

  Future<List<Map<String, dynamic>>> _cargar() async {
    final respuesta = await ApiService.get(ApiRoutes.pedidos);
    final datos = respuesta['pedidos'] ?? respuesta['data'];
    if (datos is! List) {
      throw const FormatException(
        'El servidor devolvió una lista de pedidos inválida.',
      );
    }
    return datos
        .whereType<Map>()
        .map((pedido) => Map<String, dynamic>.from(pedido))
        .where((pedido) {
          final estado = (pedido['estado']?.toString() ?? '').toLowerCase();
          return estado != 'entregado' && estado != 'cancelado';
        })
        .toList();
  }

  Future<void> _cambiarEstado(Map<String, dynamic> pedido) async {
    final id = pedido['id']?.toString();
    final siguiente = PedidoEstados.siguiente(
      pedido['estado']?.toString() ?? 'Pendiente',
    );
    if (id == null || siguiente == null || _actualizando.contains(id)) return;
    setState(() => _actualizando.add(id));
    try {
      await ApiService.put(
        ApiRoutes.pedidoEstado(id),
        {'estado': siguiente},
      );
      if (mounted) {
        setState(() => _pedidos = _cargar());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pedido actualizado a $siguiente.')),
        );
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _pedidos = _cargar());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _pedidos = _cargar());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo actualizar el pedido.')),
        );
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
              title: 'COCINA · PEDIDOS',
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
                      message: 'No se pudieron cargar los pedidos de cocina.',
                      detail: '${snap.error}',
                      onRetry: () => setState(() => _pedidos = _cargar()),
                    );
                  }
                  final list = snap.data ?? [];
                  if (list.isEmpty) {
                    return const EmptyView(message: 'No hay pedidos pendientes.');
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      setState(() => _pedidos = _cargar());
                      await _pedidos;
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final p = list[i];
                        final mesa = p['mesas'] is Map
                            ? (p['mesas'] as Map)['numero']
                            : p['mesa'];
                        return PedidoCard(
                          id: p['id'],
                          estado: p['estado']?.toString() ?? 'Pendiente',
                          total: p['total'],
                          mesa: mesa,
                          actions: Builder(
                            builder: (context) {
                              final siguiente = PedidoEstados.siguiente(
                                p['estado']?.toString() ?? 'Pendiente',
                              );
                              if (siguiente == null) {
                                return const SizedBox.shrink();
                              }
                              final id = p['id']?.toString() ?? '';
                              final actualizando = _actualizando.contains(id);
                              return SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: actualizando
                                      ? null
                                      : () => _cambiarEstado(p),
                                  style: AppTheme.primaryButtonStyle(height: 40),
                                  child: Text(
                                    actualizando
                                        ? 'ACTUALIZANDO...'
                                        : siguiente.toUpperCase(),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ),
                              );
                            },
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
                  (r) => false,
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
