import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/loading_view.dart';
import '../components/primary_button.dart';
import '../components/resena_card.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'resena_editar.dart';

class ProductoResenas extends StatefulWidget {
  const ProductoResenas({
    super.key,
    required this.item,
    this.token,
    this.usuario,
  });

  final Map<String, dynamic> item;
  final String? token;
  final Map<String, dynamic>? usuario;

  @override
  State<ProductoResenas> createState() => _ProductoResenasState();
}

class _ProductoResenasState extends State<ProductoResenas> {
  late Future<List<Map<String, dynamic>>> _resenas;

  @override
  void initState() {
    super.initState();
    _resenas = _cargar();
  }

  String? get _productoId {
    final p = widget.item['productos'];
    if (p is Map) return p['id']?.toString();
    return widget.item['id']?.toString();
  }

  Future<List<Map<String, dynamic>>> _cargar() async {
    try {
      final id = _productoId;
      if (id == null) return [];
      final r = await ApiService.get('/api/resenas/producto/$id');
      final datos = r['resenas'] ?? r['data'];
      if (datos is List) {
        return datos
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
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
            const ScreenHeader(title: 'RESEÑAS', showBack: true),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _resenas,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  final list = snap.data ?? [];
                  if (list.isEmpty) {
                    return const EmptyView(message: 'Aún no hay reseñas.');
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final r = list[i];
                      final user = r['usuarios'] is Map
                          ? (r['usuarios'] as Map)['nombre']
                          : r['nombre'];
                      return ResenaCard(
                        autor: user?.toString() ?? 'Usuario',
                        calificacion:
                            int.tryParse(r['calificacion']?.toString() ?? '') ??
                                0,
                        comentario: r['comentario']?.toString() ?? '',
                        onEdit: widget.token == null
                            ? null
                            : () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ResenaEditar(
                                      item: widget.item,
                                      resena: r,
                                      token: widget.token,
                                      usuario: widget.usuario,
                                    ),
                                  ),
                                );
                                setState(() => _resenas = _cargar());
                              },
                      );
                    },
                  );
                },
              ),
            ),
            if (widget.token != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: PrimaryButton(
                  label: 'ESCRIBIR RESEÑA',
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ResenaEditar(
                          item: widget.item,
                          token: widget.token,
                          usuario: widget.usuario,
                        ),
                      ),
                    );
                    setState(() => _resenas = _cargar());
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
