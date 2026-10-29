import 'package:flutter/material.dart';

import '../components/bottom_nav_cliente.dart';
import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/menu_product_card.dart';
import '../components/nav_cliente_actions.dart';
import '../components/screen_header.dart';
import '../services/carrito_service.dart';
import '../services/menu_cliente_service.dart';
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
    _menu = MenuClienteService.disponibles();
  }

  void _recargar() => setState(() => _menu = MenuClienteService.disponibles());

  void _agregar(Map<String, dynamic> item) {
    try {
      _carrito.agregar(item);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${MenuClienteService.nombre(item)} agregado.'),
          ),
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
            ScreenHeader(
              title: 'MENÚ',
              trailing: IconButton(
                onPressed: () => navegarCliente(
                  context,
                  index: 2,
                  currentIndex: _currentIndex,
                  token: widget.token,
                  usuario: widget.usuario,
                ),
                icon: const Icon(Icons.shopping_cart, color: Colors.white),
              ),
            ),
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
                      onRetry: _recargar,
                    );
                  }
                  final platos = snap.data ?? [];
                  if (platos.isEmpty) {
                    return const EmptyView(
                      message: 'No hay productos disponibles por ahora.',
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => _recargar(),
                    color: AppColors.primary,
                    child: GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        // Se ajustó ligeramente a 0.69 para dar más altura 
                        // y evitar el desbordamiento de 2.4 píxeles en las tarjetas.
                        childAspectRatio: 0.69,
                      ),
                      itemCount: platos.length,
                      itemBuilder: (_, i) {
                        final item = platos[i];
                        return Column(
                          children: [
                            Expanded(
                              child: MenuProductCard(
                                nombre: MenuClienteService.nombre(item),
                                precio: MenuClienteService.precioLabel(item),
                                disponible: MenuClienteService.disponible(item),
                                imagen: MenuClienteService.imagen(item),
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
                              ),
                            ),
                            // Pequeño SizedBox de seguridad por si la pantalla es muy justa
                            const SizedBox(height: 4),
                          ],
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
