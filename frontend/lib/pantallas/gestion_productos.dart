import 'package:flutter/material.dart';

import '../components/gestion_productos_list.dart';
import '../components/inventario_categoria_chips.dart';
import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/categoria_service.dart';
import '../services/producto_admin_service.dart';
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
  List<Map<String, dynamic>> _categorias = [];
  bool _cargandoCats = true;
  int? _categoriaId;

  @override
  void initState() {
    super.initState();
    _items = ProductoVentaService.listar();
    _cargarCategorias();
  }

  Future<void> _cargarCategorias() async {
    try {
      final list = await CategoriaService.listarPorTipo(
        CategoriaService.tipoProductos,
      );
      if (mounted) {
        setState(() {
          _categorias = list;
          _cargandoCats = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _cargandoCats = false);
    }
  }

  void _recargar() {
    setState(() => _items = ProductoVentaService.listar());
  }

  String? _nombreCat() {
    if (_categoriaId == null) return null;
    for (final c in _categorias) {
      if (CategoriaService.idDe(c) == _categoriaId) {
        return CategoriaService.nombreDe(c);
      }
    }
    return null;
  }

  List<Map<String, dynamic>> _filtrar(List<Map<String, dynamic>> list) {
    if (_categoriaId == null) return list;
    final nom = _nombreCat();
    // Pasamos el ítem completo (menú + productos) para leer categoria_id
    // tanto del menú como del producto anidado.
    return list
        .where((item) =>
            ProductoAdminService.perteneceCategoria(item, _categoriaId, nom))
        .toList();
  }

  Future<void> _toggle(Map<String, dynamic> item, bool visible) async {
    final id = ProductoVentaService.menuId(item);
    if (id == null) return;
    try {
      final estadoGuardado =
          await ProductoVentaService.setVisibleEnMenu(id, visible);
      if (!mounted) return;
      mostrarMensajeApp(
        context,
        estadoGuardado ? 'Visible en el menú.' : 'Oculto del menú.',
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
        builder: (_) => ProductoVentaEditar(item: item, token: widget.token),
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
              padding: EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Text(
                'Platos y bebidas a la venta.',
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ),
            InventarioCategoriaChips(
              categorias: _categorias,
              selectedId: _categoriaId,
              loading: _cargandoCats,
              onSelected: (id) => setState(() => _categoriaId = id),
            ),
            Expanded(
              child: GestionProductosList(
                future: _items,
                filtrar: _filtrar,
                categoriaId: _categoriaId,
                onRetry: _recargar,
                onEdit: _editar,
                onToggle: _toggle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
