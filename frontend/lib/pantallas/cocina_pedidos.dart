import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/loading_view.dart';
import '../components/pedido_card.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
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

  @override
  void initState() {
    super.initState();
    _pedidos = _cargar();
  }

  Future<List<Map<String, dynamic>>> _cargar() async {
    try {
      final r = await ApiService.get(ApiRoutes.pedidos);
      final datos = r['pedidos'] ?? r['data'];
      if (datos is List) {
        return datos
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .where((p) {
              final e = (p['estado']?.toString() ?? '').toLowerCase();
              return !e.contains('entreg') && !e.contains('cancel');
            })
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> _cambiarEstado(Map pedido, String nuevo) async {
    try {
      await ApiService.put(
        ApiRoutes.pedidoEstado(pedido['id']),
        {'estado': nuevo},
      );
      if (mounted) setState(() => _pedidos = _cargar());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Estado → $nuevo (local)')),
        );
        setState(() => pedido['estado'] = nuevo);
      }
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
                          actions: Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () =>
                                      _cambiarEstado(p, 'Preparando'),
                                  style: AppTheme.primaryButtonStyle(height: 40),
                                  child: const Text('PREPARANDO',
                                      style: TextStyle(fontSize: 11)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () =>
                                      _cambiarEstado(p, 'En camino'),
                                  style: AppTheme.primaryButtonStyle(height: 40),
                                  child: const Text('EN CAMINO',
                                      style: TextStyle(fontSize: 11)),
                                ),
                              ),
                            ],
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
