import 'package:flutter/material.dart';

import '../components/bottom_nav_cliente.dart';
import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/menu_product_card.dart';
import '../components/nav_cliente_actions.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/carrito_service.dart';
import '../theme/app_theme.dart';
import 'producto_detalle.dart';

class Menu extends StatefulWidget {
  const Menu({super.key, this.usuario, this.token});

  final Map<String, dynamic>? usuario;
  final String? token;

  @override
  State<Menu> createState() => _MenuState();
}

class _MenuState extends State<Menu> {
  static const int _currentIndex = 1;
  late Future<List<Map<String, dynamic>>> _menu;
  final CarritoService _carrito = CarritoService.instancia;

  @override
  void initState() {
    super.initState();
    _menu = _cargarMenu();
  }

  Future<List<Map<String, dynamic>>> _cargarMenu() async {
    final respuesta = await ApiService.get(ApiRoutes.menuDisponibles);
    final datos = respuesta['menu'];
    if (datos is! List) {
      throw const FormatException('La respuesta del menú no es válida.');
    }
    return datos
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> _recargarMenu() async {
    final menuActualizado = _cargarMenu();
    setState(() => _menu = menuActualizado);
    await menuActualizado;
  }

  String _nombre(Map<String, dynamic> item) {
    final producto = item['productos'];
    if (producto is Map) return producto['nombre']?.toString() ?? 'Producto';
    return item['nombre']?.toString() ?? 'Producto';
  }

  String _precio(Map<String, dynamic> item) {
    final producto = item['productos'];
    final valor = producto is Map
        ? double.tryParse(producto['precio']?.toString() ?? '')
        : double.tryParse(item['precio']?.toString() ?? '');
    return valor == null ? '—' : '\$${valor.toStringAsFixed(0)} COP';
  }

  bool _disponible(Map<String, dynamic> item) {
    final disp = item['disponible'];
    if (disp is bool) return disp;
    if (disp is num) return disp != 0;
    return true;
  }

  String? _imagen(Map<String, dynamic> item) {
    final producto = item['productos'];
    if (producto is Map) return producto['imagen']?.toString();
    return item['imagen']?.toString();
  }

  void _agregar(Map<String, dynamic> item) {
    try {
      _carrito.agregar(item);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${_nombre(item)} agregado al carrito.')),
        );
    } on FormatException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cols = w > 1200
        ? 5
        : w > 900
        ? 4
        : w > 600
        ? 3
        : 2;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'MENÚ'),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _menu,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: 'No se pudo cargar el menú.',
                      detail: '${snap.error}',
                      onRetry: () => setState(() => _menu = _cargarMenu()),
                    );
                  }
                  final platos = snap.data ?? [];
                  if (platos.isEmpty) {
                    return const EmptyView(
                      message: 'No hay productos disponibles por ahora.',
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: _recargarMenu,
                    color: AppColors.primary,
                    child: GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: platos.length,
                      itemBuilder: (_, i) {
                        final item = platos[i];
                        return MenuProductCard(
                          nombre: _nombre(item),
                          precio: _precio(item),
                          disponible: _disponible(item),
                          imagen: _imagen(item),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProductoDetalle(
                                  item: item,
                                  token: widget.token,
                                  usuario: widget.usuario,
                                ),
                              ),
                            );
                          },
                          onPedir: () => _agregar(item),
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
      bottomNavigationBar: BottomNavCliente(
        currentIndex: _currentIndex,
        onTap: (i) => navegarCliente(
          context,
          index: i,
          currentIndex: _currentIndex,
          token: widget.token,
          usuario: widget.usuario,
        ),
      ),
    );
  }
}
