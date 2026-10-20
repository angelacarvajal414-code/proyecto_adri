import 'package:flutter/material.dart';
import '../components/producto_imagen.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'producto_editar.dart';

class GestionMenu extends StatefulWidget {
  const GestionMenu({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<GestionMenu> createState() => _GestionMenuState();
}

class _GestionMenuState extends State<GestionMenu> {
  late Future<List<Map<String, dynamic>>> _items;

  @override
  void initState() {
    super.initState();
    _items = _cargar();
  }

  Future<List<Map<String, dynamic>>> _cargar() async {
    try {
      final r = await ApiService.get(ApiRoutes.menu);
      final datos = r['menu'] ?? r['data'] ?? r['productos'];
      if (datos is List) {
        return datos.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> _recargar() async {
    setState(() => _items = _cargar());
  }

  String _nombre(Map m) {
    final p = m['productos'];
    if (p is Map) return p['nombre']?.toString() ?? 'Producto';
    return m['nombre']?.toString() ?? 'Producto';
  }

  String _precio(Map m) {
    final p = m['productos'];
    final v = p is Map ? p['precio'] : m['precio'];
    final n = double.tryParse(v?.toString() ?? '');
    return n == null ? '—' : '\$${n.toStringAsFixed(0)}';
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
                      'GESTIÓN DE MENÚ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      final ok = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductoEditar(
                            token: widget.token,
                            usuario: widget.usuario,
                          ),
                        ),
                      );
                      if (ok == true) _recargar();
                    },
                    icon: const Icon(Icons.add, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _items,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  }
                  final list = snap.data ?? [];
                  if (list.isEmpty) {
                    return const Center(
                      child: Text('Sin productos en el menú.',
                          style: TextStyle(color: Colors.white70)),
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: _recargar,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final item = list[i];
                        final prod = item['productos'] is Map
                            ? Map<String, dynamic>.from(item['productos'] as Map)
                            : item;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.cardDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Row(
                            children: [
                              productoImagen(
                                prod['imagen']?.toString(),
                                _nombre(item),
                                width: 56,
                                height: 56,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_nombre(item),
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold)),
                                    Text(_precio(item),
                                        style: const TextStyle(
                                            color: Colors.white70, fontSize: 13)),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.white70),
                                onPressed: () async {
                                  final ok = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProductoEditar(
                                        item: item,
                                        token: widget.token,
                                        usuario: widget.usuario,
                                      ),
                                    ),
                                  );
                                  if (ok == true) _recargar();
                                },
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
