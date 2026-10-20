import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class HistorialVentas extends StatefulWidget {
  const HistorialVentas({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<HistorialVentas> createState() => _HistorialVentasState();
}

class _HistorialVentasState extends State<HistorialVentas> {
  late Future<List<Map<String, dynamic>>> _pedidos;
  double _totalVentas = 0;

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
        final list = datos
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .where((p) {
              final e = (p['estado']?.toString() ?? '').toLowerCase();
              return e.contains('entreg');
            })
            .toList();
        _totalVentas = list.fold(0.0, (s, p) {
          return s + (double.tryParse(p['total']?.toString() ?? '') ?? 0);
        });
        return list;
      }
    } catch (_) {}
    return [];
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
                    child: Text('HISTORIAL DE VENTAS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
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
                        child: CircularProgressIndicator(color: AppColors.primary));
                  }
                  final list = snap.data ?? [];
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            const Text('TOTAL VENTAS (entregados)',
                                style: TextStyle(color: Colors.white70, fontSize: 12)),
                            Text(
                              '\$${_totalVentas.toStringAsFixed(0)} COP',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold),
                            ),
                            Text('${list.length} pedidos',
                                style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (list.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text('Sin ventas registradas.',
                                style: TextStyle(color: Colors.white70)),
                          ),
                        )
                      else
                        ...list.map((p) => Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.cardDark,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Pedido #${p['id']}',
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold)),
                                        Text(
                                          p['fecha']?.toString().substring(0, 10) ?? '',
                                          style: const TextStyle(
                                              color: Colors.white54, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '\$${p['total'] ?? 0}',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            )),
                    ],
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
