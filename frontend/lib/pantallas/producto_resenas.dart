import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/primary_button.dart';
import '../components/resena_card.dart';
import '../components/screen_header.dart';
import '../services/menu_cliente_service.dart';
import '../services/resena_cliente_service.dart';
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

  int? get _productoId => MenuClienteService.productoId(widget.item);

  @override
  void initState() {
    super.initState();
    _resenas = _cargar();
  }

  Future<List<Map<String, dynamic>>> _cargar() async {
    final id = _productoId;
    if (id == null) {
      throw const FormatException('No se encontró el ID del producto.');
    }
    return ResenaClienteService.porProducto(id);
  }

  void _recargar() => setState(() => _resenas = _cargar());

  Future<void> _abrirEditar([Map<String, dynamic>? resena]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResenaEditar(
          item: widget.item,
          resena: resena,
          token: widget.token,
          usuario: widget.usuario,
        ),
      ),
    );
    _recargar();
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
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudieron cargar las reseñas.',
                      detail: '${snap.error}',
                      onRetry: _recargar,
                    );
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
                            : () => _abrirEditar(r),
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
                  onPressed: () => _abrirEditar(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
