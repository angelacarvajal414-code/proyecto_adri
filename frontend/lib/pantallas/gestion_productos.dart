import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/mensaje_app.dart';
import '../components/producto_venta_tile.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/producto_venta_service.dart';
import '../theme/app_theme.dart';
import 'producto_venta_editar.dart';

class GestionProductos extends StatefulWidget {
  const GestionProductos({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<GestionProductos> createState() => _GestionProductosState();
}

class _GestionProductosState extends State<GestionProductos> {
  late Future<List<Map<String, dynamic>>> _items;

  @override
  void initState() {
    super.initState();
    _items = ProductoVentaService.listar();
  }

  void _recargar() {
    final f = ProductoVentaService.listar();
    setState(() {
      _items = f;
    });
  }

  Future<void> _toggle(Map<String, dynamic> item, bool visible) async {
    final id = ProductoVentaService.menuId(item);
    if (id == null) return;
    try {
      await ProductoVentaService.setVisibleEnMenu(id, visible);
      if (!mounted) return;
      mostrarMensajeApp(
        context,
        visible ? 'Visible en el menú.' : 'Oculto del menú.',
      );
      _recargar();
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (_) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo actualizar.');
    }
  }

  Future<void> _editar(Map<String, dynamic> item) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductoVentaEditar(
          item: item,
          token: widget.token,
        ),
      ),
    );
    if (ok == true) _recargar();
  }

  Future<void> _nuevo() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductoVentaEditar(token: widget.token),
      ),
    );
    if (ok == true) _recargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'GESTIÓN DE PRODUCTOS',
              showBack: true,
              trailing: IconButton(
                onPressed: _nuevo,
                icon: const Icon(Icons.add, color: Colors.white),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Platos y bebidas a la venta. Activa o desactiva su '
                'visualización en el menú.',
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _items,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudieron cargar los productos.',
                      detail: '${snap.error}',
                      onRetry: _recargar,
                    );
                  }
                  final list = snap.data ?? [];
                  if (list.isEmpty) {
                    return const EmptyView(
                      message:
                          'No hay productos de venta. Agrega uno o sincroniza '
                          'desde Gestión de menú.',
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      _recargar();
                      try {
                        await _items;
                      } catch (_) {}
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final item = list[i];
                        return ProductoVentaTile(
                          nombre: ProductoVentaService.nombre(item),
                          precio: ProductoVentaService.precio(item),
                          imagen: ProductoVentaService.imagen(item),
                          stock: ProductoVentaService.stockDe(item),
                          visible: ProductoVentaService.visibleEnMenu(item),
                          onEdit: () => _editar(item),
                          onToggleVisible: (v) => _toggle(item, v),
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
