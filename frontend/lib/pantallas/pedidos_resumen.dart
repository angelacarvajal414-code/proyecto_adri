import 'package:flutter/material.dart';
import '../components/error_view.dart';
import '../services/api_service.dart';
import '../services/pedido_estados.dart';
import '../theme/app_theme.dart';
import '../components/mensaje_app.dart';

class PedidosResumen extends StatefulWidget {
  const PedidosResumen({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<PedidosResumen> createState() => _PedidosResumenState();
}

class _PedidosResumenState extends State<PedidosResumen> {
  late Future<List<Map<String, dynamic>>> _pedidos;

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
        .toList();
  }

  Future<void> _cambiarEstado(Map p, String estado) async {
    try {
      await ApiService.put(ApiRoutes.pedidoEstado(p['id']), {'estado': estado});
      if (mounted) {
        mostrarMensajeApp(context, 'Estado → $estado');
        setState(() => _pedidos = _cargar());
      }
    } on ApiException catch (error) {
      if (mounted) {
        mostrarMensajeApp(context, error.message);
        setState(() => _pedidos = _cargar());
      }
    } catch (_) {
      if (mounted) {
        mostrarMensajeApp(context, 'No se pudo actualizar el pedido.');
        setState(() => _pedidos = _cargar());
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
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Expanded(
                    child: Text(
                      'TODOS LOS PEDIDOS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _pedidos,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudieron cargar los pedidos.',
                      detail: '${snap.error}',
                      onRetry: () => setState(() => _pedidos = _cargar()),
                    );
                  }
                  final list = snap.data ?? [];
                  if (list.isEmpty) {
                    return const Center(
                      child: Text(
                        'Sin pedidos.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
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
                        final siguiente = PedidoEstados.siguiente(
                          p['estado']?.toString() ?? '',
                        );
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.cardDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pedido #${p['id']}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Total: \$${p['total'] ?? 0}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  SizedBox(
                                    width: 110,
                                    height: 40,
                                    child: ElevatedButton(
                                      onPressed: siguiente == null
                                          ? null
                                          : () => _cambiarEstado(p, siguiente),
                                      style: ElevatedButton.styleFrom(
                                        fixedSize: const Size(110, 40),
                                        padding: EdgeInsets.zero,
                                        backgroundColor: AppColors.primary,
                                        disabledBackgroundColor:
                                            AppColors.primary,
                                        foregroundColor: Colors.white,
                                        disabledForegroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          side: const BorderSide(
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        siguiente ??
                                            p['estado']?.toString() ??
                                            '—',
                                        style: const TextStyle(fontSize: 11),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 110,
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.white70),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      p['estado']?.toString() ?? '—',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.orangeAccent,
                                      ),
                                    ),
                                  ),
                                ],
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
          ],
        ),
      ),
    );
  }
}
