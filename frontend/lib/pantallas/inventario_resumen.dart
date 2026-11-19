import 'package:flutter/material.dart';

import '../components/inventario_categoria_chips.dart';
import '../components/inventario_resumen_body.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/categoria_service.dart';
import '../services/producto_admin_service.dart';
import '../theme/app_theme.dart';
import 'inventario_producto_form.dart';
import 'stock_actualizar.dart';

class InventarioResumen extends StatefulWidget {
  const InventarioResumen({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<InventarioResumen> createState() => _InventarioResumenState();
}

class _InventarioResumenState extends State<InventarioResumen>
    with SingleTickerProviderStateMixin {
  late Future<List<Map<String, dynamic>>> _productos;
  late TabController _tabs;
  List<Map<String, dynamic>> _categorias = [];
  bool _cargandoCats = true;
  int? _categoriaId;

  @override
  void initState() {
    super.initState();
    _productos = ProductoAdminService.listarInventario();
    _tabs = TabController(length: 3, vsync: this)
      ..addListener(() {
        if (!_tabs.indexIsChanging) setState(() {});
      });
    _cargarCategorias();
  }

  Future<void> _cargarCategorias() async {
    try {
      final list = await CategoriaService.listarPorTipo(
        CategoriaService.tipoInventario,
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

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _recargar() async {
    final f = ProductoAdminService.listarInventario();
    setState(() => _productos = f);
    try {
      await f;
    } catch (_) {}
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
    return ProductoAdminService.filtrarInventario(
      productos: list,
      pestana: _tabs.index,
      categoriaId: _categoriaId,
      nombreCategoria: _nombreCat(),
    );
  }

  Future<void> _agregar() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const InventarioProductoForm()),
    );
    if (ok == true && mounted) await _recargar();
  }

  Future<void> _actualizar(Map<String, dynamic> p) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => StockActualizar(producto: p, token: widget.token),
      ),
    );
    if (ok == true) _recargar();
  }

  Future<void> _eliminar(Map<String, dynamic> producto) async {
    final id = int.tryParse(
      (producto['id_producto'] ?? producto['id'])?.toString() ?? '',
    );
    if (id == null) {
      _mostrarMensaje('No se encontró el ID del insumo.');
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text(
          'Eliminar insumo',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '¿Deseas eliminar "${ProductoAdminService.nombreDe(producto)}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCELAR'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'ELIMINAR',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    try {
      await ProductoAdminService.eliminar(id);
      if (!mounted) return;
      _recargar();
      _mostrarMensaje('Insumo eliminado correctamente.');
    } on ApiException catch (e) {
      if (mounted) _mostrarMensaje(e.message);
    } catch (e) {
      if (mounted) _mostrarMensaje('No se pudo eliminar el insumo: $e');
    }
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'INVENTARIO · INSUMOS',
              showBack: true,
              trailing: IconButton(
                onPressed: _agregar,
                icon: const Icon(Icons.add, color: Colors.white),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Text(
                'Insumos (carnes, aseo…). No van al menú de venta.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ),
            TabBar(
              controller: _tabs,
              isScrollable: true,
              labelColor: AppColors.primary,
              unselectedLabelColor: Colors.white60,
              indicatorColor: AppColors.primary,
              tabs: const [
                Tab(text: 'TODOS'),
                Tab(text: 'STOCK BAJO'),
                Tab(text: 'SIN STOCK'),
              ],
            ),
            InventarioCategoriaChips(
              categorias: _categorias,
              selectedId: _categoriaId,
              loading: _cargandoCats,
              onSelected: (id) => setState(() => _categoriaId = id),
            ),
            Expanded(
              child: InventarioResumenBody(
                future: _productos,
                filtrar: _filtrar,
                onRetry: _recargar,
                onActualizar: _actualizar,
                onEliminar: _eliminar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
