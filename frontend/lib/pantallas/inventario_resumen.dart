import 'package:flutter/material.dart';

import '../components/empty_view.dart';
import '../components/error_view.dart';
import '../components/loading_view.dart';
import '../components/screen_header.dart';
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
  static const Map<String, String> _imagenesPorProducto = {
    'aceite': 'assets/imagenes/aceite.jpg',
    'ajiaco': 'assets/imagenes/ajiaco.jpg',
    'ajo': 'assets/imagenes/ajo.jpg',
    'alitas': 'assets/imagenes/alitas.jpg',
    'alitas bbq': 'assets/imagenes/alitas-BBQ.jpg',
    'arroz': 'assets/imagenes/arroz.jpg',
    'arroz con pollo': 'assets/imagenes/arrozpollo.jpg',
    'arroz paisa': 'assets/imagenes/arroz_paisa.jpg',
    'bandeja paisa': 'assets/imagenes/paisita.jpg',
    'carne molida': 'assets/imagenes/carne_molida.jpg',
    'cilantro': 'assets/imagenes/Cilantro.jpg',
    'cerdo': 'assets/imagenes/cerdo.jpg',
    'crema': 'assets/imagenes/crema_leche.jpg',
    'filete pescado': 'assets/imagenes/filete_pescado.jpg',
    'frijoles': 'assets/imagenes/frijoles_grano.jpg',
    'garbanzo': 'assets/imagenes/garbanzo.jpg',
    'higado': 'assets/imagenes/higado.jpg',
    'jabon loza': 'assets/imagenes/jabon loza.jpg',
    'jabon manos': 'assets/imagenes/javon manosjpg.jpg',
    'lechuga': 'assets/imagenes/lechuga.jpg',
    'lentejas': 'assets/imagenes/lentejas.jpg',
    'limon': 'assets/imagenes/limon.jpg',
    'limpieza': 'assets/imagenes/limpido.jpg',
    'limpiadores': 'assets/imagenes/limpiones.jpg',
    'pasta': 'assets/imagenes/pasta.jpg',
    'pescado frito': 'assets/imagenes/pescadofrito.jpg',
    'pimenton': 'assets/imagenes/pimentones.jpg',
    'pollo': 'assets/imagenes/pollo_penir.jpg',
    'remolacha': 'assets/imagenes/remolacha.jpg',
    'sancocho': 'assets/imagenes/sancocho.jpg',
    'tomate': 'assets/imagenes/tomate.jpg',
    'zanahoria': 'assets/imagenes/zanahoria.jpg',
  };

  late Future<List<Map<String, dynamic>>> _productos;
  late TabController _tabController;

  final List<Map<String, dynamic>> _filtros = [
    {'nombre': 'TODOS', 'icono': Icons.apps},
    {'nombre': 'STOCK BAJO', 'icono': Icons.warning_amber_rounded},
    {'nombre': 'SIN STOCK', 'icono': Icons.remove_shopping_cart_outlined},
  ];

  @override
  void initState() {
    super.initState();
    _productos = ProductoAdminService.listarInventario();
    _tabController = TabController(length: _filtros.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _recargar() async {
    final productos = ProductoAdminService.listarInventario();
    setState(() => _productos = productos);
    try {
      await productos;
    } catch (_) {
      // FutureBuilder muestra el error y ofrece la acción de reintento.
    }
  }

  int _stock(Map<String, dynamic> p) =>
      num.tryParse(p['stock']?.toString() ?? '')?.toInt() ?? 0;

  int _stockMinimo(Map<String, dynamic> p) =>
      num.tryParse(p['stock_minimo']?.toString() ?? '')?.toInt() ?? 5;

  bool _stockBajo(Map<String, dynamic> p) =>
      _stock(p) <= _stockMinimo(p);

  String _nombreProducto(Map<String, dynamic> p) {
    final raw = p['nombre']?.toString().trim();
    if (raw != null && raw.isNotEmpty) return raw;

    final categoria = p['categoria']?.toString().trim();
    if (categoria != null && categoria.isNotEmpty) return categoria;

    return 'Sin nombre';
  }

  String? _imagenProducto(Map<String, dynamic> p) {
    final direct = p['imagen_url'] ?? p['imagen'] ?? p['foto'];
    if (direct != null && direct.toString().trim().isNotEmpty) {
      return direct.toString();
    }

    final nombre = _nombreProducto(p).toLowerCase();
    final clave = nombre.replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

    final match = _imagenesPorProducto.entries.firstWhere(
      (entry) =>
          entry.key == nombre ||
          entry.key == clave ||
          nombre.contains(entry.key) ||
          entry.key.contains(nombre) ||
          clave.contains(entry.key) ||
          entry.key.contains(clave),
      orElse: () => const MapEntry('', ''),
    );

    return match.value.isEmpty ? null : match.value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'INVENTARIO',
              showBack: true,
              trailing: IconButton(
                tooltip: 'Agregar artículo',
                onPressed: _agregarArticulo,
                icon: const Icon(Icons.add, color: Colors.white),
              ),
            ),

            // Filtros por estado del inventario
            Container(
              color: AppColors.background,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                labelColor: Colors.amber,
                unselectedLabelColor: Colors.white60,
                indicatorColor: Colors.amber,
                indicatorWeight: 3,
                tabs: _filtros.map((cat) {
                  return Tab(
                    icon: Icon(cat['icono'] as IconData, size: 20),
                    text: cat['nombre'] as String,
                  );
                }).toList(),
              ),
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
                  final list = snap.data ?? [];
                  final bajos = list.where(_stockBajo).length;

                  if (list.isEmpty) {
                    return const EmptyView(
                      message: 'No hay artículos de inventario fuera del menú.',
                    );
                  }

                  return Column(
                    children: [
                      // Alerta global de stock bajo
                      if (bajos > 0)
                        Container(
                          margin: const EdgeInsets.all(12),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.orangeAccent.withValues(alpha: 0.1),
                            border: Border.all(color: Colors.orangeAccent),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded,
                                  color: Colors.orangeAccent),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'ALERTA · $bajos artículo(s) en su mínimo de stock',
                                  style: const TextStyle(
                                    color: Colors.orangeAccent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Vista de cuadrícula filtrada por pestañas
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: _filtros.map((cat) {
                            return _buildGridFiltro(
                              list,
                              cat['nombre'] as String,
                            );
                          }).toList(),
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

  Future<void> _agregarArticulo() async {
    final creado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const InventarioProductoForm()),
    );
    if (creado == true && mounted) await _recargar();
  }

  Widget _buildGridFiltro(
      List<Map<String, dynamic>> listaOriginal, String filtro) {
    final list = switch (filtro) {
      'STOCK BAJO' => listaOriginal.where(_stockBajo).toList(),
      'SIN STOCK' => listaOriginal.where((p) => _stock(p) == 0).toList(),
      _ => listaOriginal,
    };

    if (list.isEmpty) {
      return const Center(
        child: Text(
          'No hay artículos para este filtro',
          style: TextStyle(color: Colors.white54, fontSize: 15),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => _recargar(),
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: list.length,
        itemBuilder: (context, i) {
          final p = list[i];
          final String nombre = _nombreProducto(p);
          final int cantStock = _stock(p);
          final String? urlImagen = _imagenProducto(p);

          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _stockBajo(p)
                    ? Colors.orangeAccent.withValues(alpha: 0.6)
                    : Colors.white10,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Imagen del producto
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: _buildProductoImage(urlImagen),
                  ),
                ),

                // Información del artículo (Nombre, Stock y Botón Actualizar)
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 14,
                            color: _stockBajo(p)
                                ? Colors.orangeAccent
                                : Colors.greenAccent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Stock: $cantStock',
                            style: TextStyle(
                              color: _stockBajo(p)
                                  ? Colors.orangeAccent
                                  : Colors.greenAccent,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 34,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white10,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () async {
                            final ok = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StockActualizar(
                                  producto: p,
                                  token: widget.token,
                                ),
                              ),
                            );
                            if (ok == true) _recargar();
                          },
                          child: const Text(
                            'Actualizar',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductoImage(String? urlImagen) {
    if (urlImagen == null || urlImagen.isEmpty) {
      return _buildPlaceholderImage();
    }

    if (urlImagen.startsWith('http')) {
      return Image.network(
        urlImagen,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.amber,
            ),
          );
        },
      );
    }

    return Image.asset(
      urlImagen,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.white.withValues(alpha: 0.05),
      child: const Center(
        child: Icon(
          Icons.fastfood_outlined,
          color: Colors.white38,
          size: 36,
        ),
      ),
    );
  }
}