import 'package:flutter/material.dart';
import '../components/producto_imagen.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'producto_editar.dart';

class GestionMenu extends StatefulWidget {
  const GestionMenu({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;
  @override
  State<GestionMenu> createState() => _GestionMenuState();
}

class _GestionMenuState extends State<GestionMenu> {
  late Future<List<Map<String, dynamic>>> _items;
  bool _agregandoProducto = false;

  @override
  void initState() {
    super.initState();
    _items = _cargar();
  }

  Future<List<Map<String, dynamic>>> _cargar() async {
    final respuesta = await ApiService.get(ApiRoutes.menu);
    final datos =
        respuesta['menu'] ?? respuesta['data'] ?? respuesta['productos'];
    if (datos is! List) {
      throw const FormatException('La respuesta del menú no es válida.');
    }
    return datos
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> _recargar() async {
    setState(() => _items = _cargar());
  }

  Future<void> _eliminarDelMenu(Map<String, dynamic> item) async {
    final menuId = int.tryParse(item['id']?.toString() ?? '');
    if (menuId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se encontró el ID del elemento del menú.'),
        ),
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text(
          'Quitar del menú',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '¿Quieres quitar ${_nombre(item)} del menú? '
          'El producto y su inventario no se eliminarán.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCELAR'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'QUITAR',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    try {
      final respuesta = await ApiService.delete(ApiRoutes.menuItem(menuId));
      if (!mounted) return;
      setState(() => _items = _cargar());
      final mensaje =
          respuesta['mensaje']?.toString() ??
          '${_nombre(item)} se quitó del menú.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(mensaje)));
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo quitar del menú: ${error.message}'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo quitar del menú: $error')),
        );
      }
    }
  }

  int? _productoId(Map item) {
    final producto = item['productos'];
    final id = producto is Map
        ? producto['id_producto'] ?? producto['id']
        : item['id_producto'] ?? item['producto_id'];
    return int.tryParse(id?.toString() ?? '');
  }

  Future<void> _agregarProductoExistente() async {
    setState(() => _agregandoProducto = true);
    try {
      final respuesta = await ApiService.get(ApiRoutes.productos);
      final datos = respuesta['productos'];
      if (datos is! List) {
        throw const FormatException('La respuesta de productos no es válida.');
      }

      final menuActual = await _items;
      final menuPorProducto = <int, Map<String, dynamic>>{};
      for (final menuItem in menuActual) {
        final productoId = _productoId(menuItem);
        if (productoId != null) {
          menuPorProducto.putIfAbsent(productoId, () => menuItem);
        }
      }
      final productos = datos
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (productos.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                datos.isEmpty
                    ? 'No hay productos registrados.'
                    : 'No se encontraron productos válidos para sincronizar.',
              ),
            ),
          );
        }
        return;
      }

      var agregados = 0;
      var reactivados = 0;
      var yaActivos = 0;
      final errores = <String>[];
      for (final producto in productos) {
        final productoId = _productoId(producto);
        if (productoId == null) continue;

        try {
          if (producto['disponibilidad'] != true) {
            await ApiService.put(ApiRoutes.productoDisponibilidad(productoId), {
              'disponibilidad': true,
            });
          }

          final menuItem = menuPorProducto[productoId];
          if (menuItem == null) {
            await ApiService.post(ApiRoutes.menu, {
              'producto_id': productoId,
              'disponible': true,
            });
            agregados++;
          } else if (menuItem['disponible'] != true) {
            final menuId = int.tryParse(menuItem['id']?.toString() ?? '');
            if (menuId == null) {
              throw const FormatException(
                'El elemento de menú existente no tiene un ID válido.',
              );
            }
            await ApiService.put(ApiRoutes.menuItem(menuId), {
              'disponible': true,
            });
            reactivados++;
          } else {
            yaActivos++;
          }
        } catch (error) {
          errores.add('${_nombre(producto)}: $error');
        }
      }

      if (!mounted) return;
      setState(() => _items = _cargar());
      final mensaje = errores.isEmpty
          ? '$agregados agregados, $reactivados reactivados y '
                '$yaActivos ya estaban activos en el menú.'
          : '$agregados agregados, $reactivados reactivados; '
                '${errores.length} no se pudieron sincronizar: '
                '${errores.first}';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(mensaje)));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo agregar el producto: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _agregandoProducto = false);
    }
  }

  String _nombre(Map m) {
    final p = m['productos'];
    if (p is Map) return p['nombre']?.toString() ?? 'Producto';
    return m['nombre']?.toString() ?? 'Producto';
  }

  String _precio(Map m) {
    final p = m['productos'];
    final v = p is Map ? p['precio'] : m['precio'];
    final n = double.tryParse(v?.toString() ?? '');
    return n == null ? '—' : '\$${n.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Expanded(
                    child: Text(
                      'GESTIÓN DE MENÚ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Crear producto',
                    onPressed: () async {
                      final ok = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductoEditar(
                            token: widget.token,
                            usuario: widget.usuario,
                          ),
                        ),
                      );
                      if (ok == true) _recargar();
                    },
                    icon: const Icon(Icons.add, color: Colors.white),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _agregandoProducto
                      ? null
                      : _agregarProductoExistente,
                  style: AppTheme.primaryButtonStyle(height: 46),
                  icon: _agregandoProducto
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.playlist_add),
                  label: Text(
                    _agregandoProducto
                        ? 'CONECTANDO CON EL MENÚ...'
                        : 'SINCRONIZAR PRODUCTOS CON EL MENÚ',
                  ),
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _items,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }
                  if (snap.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'No se pudo cargar el menú.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${snap.error}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: _recargar,
                              child: const Text('REINTENTAR'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final list = snap.data ?? [];
                  if (list.isEmpty) {
                    return const Center(
                      child: Text(
                        'Sin productos en el menú.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: _recargar,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final item = list[i];
                        final prod = item['productos'] is Map
                            ? Map<String, dynamic>.from(
                                item['productos'] as Map,
                              )
                            : item;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.cardDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Row(
                            children: [
                              productoImagen(
                                prod['imagen']?.toString(),
                                _nombre(item),
                                width: 56,
                                height: 56,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _nombre(item),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      _precio(item),
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Quitar del menú',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () => _eliminarDelMenu(item),
                              ),
                              IconButton(
                                tooltip: 'Editar producto',
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.white70,
                                ),
                                onPressed: () async {
                                  final ok = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProductoEditar(
                                        item: item,
                                        token: widget.token,
                                        usuario: widget.usuario,
                                      ),
                                    ),
                                  );
                                  if (ok == true) _recargar();
                                },
                              ),
                            ],
                          ),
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
