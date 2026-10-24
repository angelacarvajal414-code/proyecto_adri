import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'stock_actualizar.dart';

class InventarioResumen extends StatefulWidget {
  const InventarioResumen({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<InventarioResumen> createState() => _InventarioResumenState();
}

class _InventarioResumenState extends State<InventarioResumen> {
  late Future<List<Map<String, dynamic>>> _productos;

  @override
  void initState() {
    super.initState();
    _productos = _cargar();
  }

  Future<List<Map<String, dynamic>>> _cargar() async {
    try {
      final r = await ApiService.get(ApiRoutes.productos);
      final datos = r['productos'] ?? r['data'];
      if (datos is List) {
        return datos
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  int _stock(Map p) => int.tryParse(p['stock']?.toString() ?? '') ?? 0;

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
                      'INVENTARIO',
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
                future: _productos,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }
                  final list = snap.data ?? [];
                  final bajos = list.where((p) => _stock(p) <= 5).length;
                  return Column(
                    children: [
                      if (bajos > 0)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.orangeAccent),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'ALERTA · $bajos producto(s) con stock bajo (≤5)',
                            style: const TextStyle(color: Colors.orangeAccent),
                          ),
                        ),
                      Expanded(
                        child: list.isEmpty
                            ? const Center(
                                child: Text(
                                  'Sin productos.',
                                  style: TextStyle(color: Colors.white),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: list.length,
                                itemBuilder: (_, i) {
                                  final p = list[i];
                                  final stock = _stock(p);
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: AppColors.cardDark,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: stock <= 5
                                            ? Colors.orangeAccent
                                            : AppColors.cardBorder,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                p['nombre']?.toString() ?? '—',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                'Stock: $stock',
                                                style: TextStyle(
                                                  color: stock <= 5
                                                      ? Colors.white
                                                      : Colors.green,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () async {
                                            final ok =
                                                await Navigator.push<bool>(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        StockActualizar(
                                                          producto: p,
                                                          token: widget.token,
                                                        ),
                                                  ),
                                                );
                                            if (ok == true) {
                                              setState(
                                                () => _productos = _cargar(),
                                              );
                                            }
                                          },
                                          child: const Text(
                                            'Actualizar',
                                            style: TextStyle(
                                              color: Colors.white,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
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