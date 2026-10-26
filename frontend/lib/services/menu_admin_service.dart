import 'api_service.dart';

class MenuAdminService {
  static int? productoId(Map item) {
    final producto = item['productos'];
    final id = producto is Map
        ? producto['id_producto'] ?? producto['id']
        : item['id_producto'] ?? item['producto_id'] ?? item['id'];
    return int.tryParse(id?.toString() ?? '');
  }

  static String nombre(Map m) {
    final p = m['productos'];
    if (p is Map) return p['nombre']?.toString() ?? 'Producto';
    return m['nombre']?.toString() ?? 'Producto';
  }

  static String precio(Map m) {
    final p = m['productos'];
    final v = p is Map ? p['precio'] : m['precio'];
    final n = double.tryParse(v?.toString() ?? '');
    return n == null ? '—' : '\$${n.toStringAsFixed(0)}';
  }

  static String? imagen(Map m) {
    final p = m['productos'];
    if (p is Map) return p['imagen']?.toString();
    return m['imagen']?.toString();
  }

  static Future<List<Map<String, dynamic>>> listarMenu() async {
    final respuesta = await ApiService.get(ApiRoutes.menu);
    final datos =
        respuesta['menu'] ?? respuesta['data'] ?? respuesta['productos'];
    if (datos is! List) {
      throw const FormatException('La respuesta del menú no es válida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<void> quitarDelMenu(int menuId) async {
    await ApiService.delete(ApiRoutes.menuItem(menuId));
  }

  /// Sincroniza todos los productos al menú (agrega o reactiva).
  static Future<String> sincronizarProductos() async {
    final respuesta = await ApiService.get(ApiRoutes.productos);
    final datos = respuesta['productos'];
    if (datos is! List) {
      throw const FormatException('La respuesta de productos no es válida.');
    }

    final menuActual = await listarMenu();
    final menuPorProducto = <int, Map<String, dynamic>>{};
    for (final menuItem in menuActual) {
      final pid = productoId(menuItem);
      if (pid != null) menuPorProducto.putIfAbsent(pid, () => menuItem);
    }

    final productos = datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    if (productos.isEmpty) {
      return 'No hay productos registrados.';
    }

    var agregados = 0;
    var reactivados = 0;
    var yaActivos = 0;
    var errores = 0;

    for (final producto in productos) {
      final pid = productoId(producto);
      if (pid == null) continue;
      try {
        if (producto['disponibilidad'] != true) {
          await ApiService.put(
            ApiRoutes.productoDisponibilidad(pid),
            {'disponibilidad': true},
          );
        }
        final menuItem = menuPorProducto[pid];
        if (menuItem == null) {
          await ApiService.post(ApiRoutes.menu, {
            'producto_id': pid,
            'disponible': true,
          });
          agregados++;
        } else if (menuItem['disponible'] != true) {
          final menuId = int.tryParse(menuItem['id']?.toString() ?? '');
          if (menuId == null) throw const FormatException('ID menú inválido');
          await ApiService.put(ApiRoutes.menuItem(menuId), {
            'disponible': true,
          });
          reactivados++;
        } else {
          yaActivos++;
        }
      } catch (_) {
        errores++;
      }
    }

    return '$agregados agregados, $reactivados reactivados, '
        '$yaActivos activos'
        '${errores > 0 ? ', $errores con error' : ''}';
  }
}
