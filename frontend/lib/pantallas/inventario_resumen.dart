import 'package:flutter/material.dart';
import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/inventario_categoria_chips.dart';
import '../components/inventario_grid.dart';
import '../components/loading_view.dart';
import '../components/screen_header.dart';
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
    var stock = list;
    if (_tabs.index == 1) {
      stock = list.where(ProductoAdminService.stockBajo).toList();
    } else if (_tabs.index == 2) {
      stock = list.where((p) => ProductoAdminService.stockDe(p) == 0).toList();
    }
    final nom = _nombreCat();
    return stock
        .where((p) =>
            ProductoAdminService.perteneceCategoria(p, _categoriaId, nom))
        .toList();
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
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _productos,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudo cargar el inventario.',
                      detail: '${snap.error}',
                      onRetry: _recargar,
                    );
                  }
                  final all = snap.data ?? [];
                  if (all.isEmpty) {
                    return const EmptyView(
                        message: 'No hay insumos de inventario.');
                  }
                  final bajos =
                      all.where(ProductoAdminService.stockBajo).length;
                  final list = _filtrar(all);
                  return Column(
                    children: [
                      if (bajos > 0)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                          child: Text(
                            'ALERTA · $bajos artículo(s) en mínimo de stock',
                            style: const TextStyle(
                              color: Colors.orangeAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      Expanded(
                        child: InventarioGrid(
                          productos: list,
                          onRefresh: _recargar,
                          onActualizar: _actualizar,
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
