import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/carrito_service.dart';
import 'carrito.dart';
import 'iniciosesion.dart';
import 'pedidos.dart';
import 'perfilcliente.dart';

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
    final respuesta = await ApiService.get('/api/menu/disponibles');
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
    if (producto is Map) {
      return producto['nombre']?.toString() ?? 'Producto';
    }
    return 'Producto';
  }

  String _precio(Map<String, dynamic> item) {
    final producto = item['productos'];
    final valor = producto is Map
        ? double.tryParse(producto['precio']?.toString() ?? '')
        : null;
    return valor == null ? 'Precio no disponible' : '\$${valor.toStringAsFixed(0)} COP';
  }

  Widget _imagen(Map<String, dynamic> item) {
    final producto = item['productos'];
    final imagen = producto is Map ? producto['imagen']?.toString() : null;
    if (imagen != null && imagen.startsWith('http')) {
      return Image.network(
        imagen,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _imagenLocal(_nombre(item)),
      );
    }
    if (imagen != null && imagen.startsWith('assets/')) {
      return Image.asset(
        imagen,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _imagenLocal(_nombre(item)),
      );
    }
    return _imagenLocal(_nombre(item));
  }

  Widget _imagenLocal(String nombre) {
    final nombreNormalizado = nombre.toLowerCase();
    final ruta = switch (true) {
      _ when nombreNormalizado.contains('arroz') =>
        'assets/imagenes/arrozpollo.jpg',
      _ when nombreNormalizado.contains('bandeja') =>
        'assets/imagenes/paisita.jpg',
      _ when nombreNormalizado.contains('pasta') =>
        'assets/imagenes/pasta.jpg',
      _ when nombreNormalizado.contains('pescado') =>
        'assets/imagenes/pescadofrito.jpg',
      _ when nombreNormalizado.contains('lenteja') =>
        'assets/imagenes/lentejas.jpg',
      _ when nombreNormalizado.contains('ajiaco') =>
        'assets/imagenes/ajiaco.jpg',
      _ => null,
    };
    if (ruta == null) {
      return const ColoredBox(
        color: Color(0xFF211111),
        child: Center(
          child: Icon(Icons.restaurant, color: Colors.white, size: 48),
        ),
      );
    }
    return Image.asset(
      ruta,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.restaurant, color: Colors.white, size: 48),
      ),
    );
  }

  void _agregarAlCarrito(Map<String, dynamic> item) {
    try {
      _carrito.agregar(item);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${_nombre(item)} agregado al carrito.')),
        );
    } on FormatException catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  void _onItemTapped(int index) {
    if (index == _currentIndex) return;

    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => Menu(usuario: widget.usuario, token: widget.token),
          ),
        );
        break;
      case 1:
        break;
      case 2:
        _abrirCarrito();
        break;
      case 3:
        _abrirPedidos();
        break;
      case 4:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                Perfilcliente(usuario: widget.usuario, token: widget.token),
          ),
        );
        break;
    }
  }

  void _irAInicioSesion() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const Iniciosesion()),
    );
  }

  void _abrirCarrito() {
    if (widget.token == null) {
      _irAInicioSesion();
      return;
    }
    if (_carrito.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos un producto al carrito.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => Carrito(token: widget.token)),
    );
  }

  void _abrirPedidos() {
    if (widget.token == null) {
      _irAInicioSesion();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => Pedidos(token: widget.token)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Calculamos el ancho de la pantalla para ajustar dinámicamente las columnas en Web
    final double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = 2;
    if (screenWidth > 1200) {
      crossAxisCount = 5; // Pantallas muy grandes (Escritorio ancho)
    } else if (screenWidth > 900) {
      crossAxisCount = 4; // Laptops / Tablets horizontales
    } else if (screenWidth > 600) {
      crossAxisCount = 3; // Tablets
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'MENÚ',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),
      drawer: Drawer(
        backgroundColor: Colors.black,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFFB71C1C)),
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  'Menú Principal',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Colors.white),
              title: const Text('Inicio', style: TextStyle(color: Colors.white, fontSize: 24)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        Menu(usuario: widget.usuario, token: widget.token),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.restaurant_menu, color: Colors.white),
              title: const Text('Menú', style: TextStyle(color: Colors.white, fontSize: 24)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart, color: Colors.white),
              title: const Text('Carrito', style: TextStyle(color: Colors.white, fontSize: 24)),
              onTap: () {
                Navigator.pop(context);
                _abrirCarrito();
              },
            ),
          ],
        ),
      ),
      body: SizedBox.expand(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _menu,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'No se pudo cargar el menú.',
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => setState(() {
                          _menu = _cargarMenu();
                        }),
                        child: const Text('REINTENTAR'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final platos = snapshot.data ?? [];
            if (platos.isEmpty) {
              return const Center(
                child: Text(
                  'No hay productos disponibles por ahora.',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Column(
                    children: [
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: platos.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.72,
                        ),
                        itemBuilder: (context, index) {
                          final plato = platos[index];
                          return Card(
                            color: const Color(0xFFB71C1C),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: _imagen(plato),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 2),
                                  child: Text(
                                    _nombre(plato),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    _precio(plato),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => _agregarAlCarrito(plato),
                                  icon: const Icon(Icons.add_shopping_cart, size: 18),
                                  label: const Text('AGREGAR'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB71C1C),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: _abrirCarrito,
                          child: const Text(
                            'PEDIR AHORA',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF211111),
        selectedItemColor: const Color(0xFFB71C1C),
        unselectedItemColor: Colors.white70,
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'HOME'),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'MENÚ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'CARRITO',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_dining),
            label: 'PEDIDOS',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'YO'),
        ],
      ),
    );
  }
}