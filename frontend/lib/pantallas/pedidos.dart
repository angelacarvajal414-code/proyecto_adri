import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'registro.dart';

class Pedidos extends StatefulWidget {
  const Pedidos({super.key, required this.token});

  final String? token;

  @override
  State<Pedidos> createState() => _PedidosState();
}

class _PedidosState extends State<Pedidos> {
  late Future<List<Map<String, dynamic>>> _pedidos;

  @override
  void initState() {
    super.initState();
    _pedidos = _cargarPedidos();
  }

  Future<List<Map<String, dynamic>>> _cargarPedidos() async {
    final token = widget.token;
    if (token == null) return [];

    final respuesta = await ApiService.get(
      '/api/pedidos/mis-pedidos',
      token: token,
    );
    final datos = respuesta['pedidos'];
    if (datos is! List) {
      throw const FormatException('La respuesta de pedidos no es válida.');
    }
    return datos
        .whereType<Map>()
        .map((pedido) => Map<String, dynamic>.from(pedido))
        .toList();
  }

  Future<void> _recargar() async {
    final future = _cargarPedidos();
    setState(() => _pedidos = future);
    try {
      await future;
    } catch (_) {
      // El FutureBuilder muestra el error y permite reintentar.
    }
  }

  String _dinero(dynamic valor) {
    final numero = double.tryParse(valor?.toString() ?? '');
    if (numero == null) return 'Total no disponible';
    return '\$${numero.toStringAsFixed(0)} COP';
  }

  String _fecha(dynamic valor) {
    final fecha = DateTime.tryParse(valor?.toString() ?? '');
    if (fecha == null) return 'Fecha no disponible';
    final local = fecha.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final token = widget.token;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('MIS PEDIDOS'),
        actions: [
          if (token != null)
            IconButton(
              tooltip: 'Actualizar pedidos',
              onPressed: _recargar,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: token == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Inicia sesión para consultar tus pedidos.',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const Registro(),
                      ),
                    ),
                    child: const Text('CREAR CUENTA'),
                  ),
                ],
              ),
            )
          : FutureBuilder<List<Map<String, dynamic>>>(
              future: _pedidos,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'No se pudieron cargar tus pedidos.',
                            style: TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${snapshot.error}',
                            style: const TextStyle(color: Colors.white70),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _recargar,
                            child: const Text('REINTENTAR'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final pedidos = snapshot.data ?? [];
                if (pedidos.isEmpty) {
                  return const Center(
                    child: Text(
                      'Todavía no tienes pedidos.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _recargar,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: pedidos.length,
                    itemBuilder: (context, index) {
                      final pedido = pedidos[index];
                      final mesa = pedido['mesas'];
                      final numeroMesa =
                          mesa is Map ? mesa['numero']?.toString() : null;
                      return Card(
                        color: const Color(0xFF211111),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const Icon(
                            Icons.receipt_long,
                            color: Colors.redAccent,
                          ),
                          title: Text(
                            'Pedido #${pedido['id'] ?? ''}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${_fecha(pedido['fecha'])}'
                            '${numeroMesa == null ? '' : ' · Mesa $numeroMesa'}\n'
                            'Estado: ${pedido['estado'] ?? 'Pendiente'}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          trailing: Text(
                            _dinero(pedido['total']),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
