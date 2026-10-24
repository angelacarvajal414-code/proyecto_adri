import 'package:flutter/material.dart';

import '../components/bottom_nav_cliente.dart';
import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/menu_product_card.dart';
import '../components/nav_cliente_actions.dart';
import '../services/api_service.dart';
import '../services/carrito_service.dart';
import '../theme/app_theme.dart';
import 'menu.dart';
import 'producto_detalle.dart';

class Home extends StatefulWidget {
  const Home({super.key, this.usuario, this.token});

  final Map<String, dynamic>? usuario;
  final String? token;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // Referencia de nombres visibles en la captura: Bandeja paisa, Ajiaco,
  // Arroz con Pollo, Lentejas y Pasta Bolognesa (aparece dos veces).
  static const _platosDestacados = [
    ('Ajiaco', 'assets/imagenes/ajiaco.jpg'),
    ('Bandeja  Paisa', 'assets/imagenes/paisita.jpg'),
    ('Arroz con pollo', 'assets/imagenes/arrozpollo.jpg'),
    ('Pescado frito', 'assets/imagenes/pescadofrito.jpg'),
    ('Pasta', 'assets/imagenes/pasta.jpg'),
    ('Lentejas', 'assets/imagenes/lentejas.jpg'),
  ];

  final _busquedaController = TextEditingController();
  late Future<List<Map<String, dynamic>>> _menu;
  String _busqueda = '';

  @override
  void initState() {
    super.initState();
    _menu = _cargarMenu();
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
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
    return valor == null
        ? 'Precio no disponible'
        : '\$${valor.toStringAsFixed(0)} COP';
  }

  String? _imagen(Map<String, dynamic> item) {
    final producto = item['productos'];
    if (producto is Map) return producto['imagen']?.toString();
    return item['imagen']?.toString();
  }

  void _agregarAlCarrito(Map<String, dynamic> item) {
    try {
      CarritoService.instancia.agregar(item);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${_nombre(item)} agregado al carrito.')),
        );
    } on FormatException catch (error) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  bool _disponible(Map<String, dynamic> item) {
    final disponible = item['disponible'];
    if (disponible is bool) return disponible;
    if (disponible is num) return disponible != 0;
    return true;
  }

  void _abrirMenu() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Menu(usuario: widget.usuario, token: widget.token),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nombreUsuario = widget.usuario?['nombre']?.toString().trim();
    final saludo = nombreUsuario == null || nombreUsuario.isEmpty
        ? 'Bienvenido'
        : 'Hola, $nombreUsuario';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Row(
              children: [
                AppTheme.logo(height: 58),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'EL RINCÓN DE ADRI',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Ver menú',
                  onPressed: _abrirMenu,
                  icon: const Icon(
                    Icons.restaurant_menu,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardDark,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    saludo,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sabores del Rincón, listos para ti.',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Explora nuestro menú y encuentra tu próximo plato favorito.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _abrirMenu,
                    style: AppTheme.primaryButtonStyle(height: 46),
                    icon: const Icon(Icons.restaurant_menu),
                    label: const Text('EXPLORAR MENÚ'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'PLATOS DE NUESTRO RINCÓN',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _platosDestacados.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final plato = _platosDestacados[index];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                    child: Stack(
                      alignment: Alignment.bottomLeft,
                      children: [
                        Image.asset(
                          plato.$2,
                          width: 220,
                          height: 150,
                          fit: BoxFit.cover,
                        ),
                        Container(
                          width: 220,
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black87],
                            ),
                          ),
                          child: Text(
                            plato.$1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _busquedaController,
              onChanged: (valor) => setState(() => _busqueda = valor.trim()),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar en el menú',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                suffixIcon: _busqueda.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar búsqueda',
                        onPressed: () {
                          _busquedaController.clear();
                          setState(() => _busqueda = '');
                        },
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.textMuted,
                        ),
                      ),
                filled: true,
                fillColor: AppColors.cardDark,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'DEL MENÚ ACTUAL',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _abrirMenu,
                  child: const Text(
                    'VER TODO',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _menu,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(height: 180, child: LoadingView());
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: 'No se pudo cargar el menú.',
                    detail: '${snapshot.error}',
                    onRetry: () => setState(() => _menu = _cargarMenu()),
                  );
                }
                final query = _busqueda.toLowerCase();
                final platos = (snapshot.data ?? [])
                    .where(
                      (item) => _nombre(item).toLowerCase().contains(query),
                    )
                    .take(6)
                    .toList();
                if (platos.isEmpty) {
                  return EmptyView(
                    message: _busqueda.isEmpty
                        ? 'No hay productos disponibles por ahora.'
                        : 'No encontramos platos con ese nombre.',
                  );
                }
                return SizedBox(
                  height: 255,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: platos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final item = platos[index];
                      return SizedBox(
                        width: 175,
                        child: MenuProductCard(
                          nombre: _nombre(item),
                          precio: _precio(item),
                          disponible: _disponible(item),
                          imagen: _imagen(item),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductoDetalle(
                                item: item,
                                token: widget.token,
                                usuario: widget.usuario,
                              ),
                            ),
                          ),
                          onPedir: () => _agregarAlCarrito(item),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavCliente(
        currentIndex: 0,
        onTap: (index) => navegarCliente(
          context,
          index: index,
          currentIndex: 0,
          token: widget.token,
          usuario: widget.usuario,
        ),
      ),
    );
  }
}
