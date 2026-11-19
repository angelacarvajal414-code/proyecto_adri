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

  static bool _estaActivo(Map e) => e['disponible'] != false;

  /// Solo ítems activos del menú (oculta soft-delete).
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
        .where(_estaActivo)
        .toList();
  }

  static Future<String> quitarDelMenu(int menuId) async {
    final r = await ApiService.delete(ApiRoutes.menuItem(menuId));
    final msg = r['mensaje']?.toString();
    if (msg != null && msg.isNotEmpty) return msg;
    return 'Se quitó del menú.';
  }

  /// Agrega al menú solo productos que NUNCA han tenido fila en menu.
  /// No reactiva los que el admin quitó (disponible=false).
  static Future<String> sincronizarProductos() async {
    final respuesta = await ApiService.get(ApiRoutes.productos);
    final datos = respuesta['productos'];
    if (datos is! List) {
      throw const FormatException('La respuesta de productos no es válida.');
    }

    final respuestaMenu = await ApiService.get(ApiRoutes.menu);
    final rawMenu = respuestaMenu['menu'] ??
        respuestaMenu['data'] ??
        respuestaMenu['productos'];
    final menuActual = (rawMenu is List ? rawMenu : const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    // producto_id → fila de menú (activa o no)
    final menuPorProducto = <int, Map<String, dynamic>>{};
    for (final menuItem in menuActual) {
      final pid = productoId(menuItem);
      if (pid != null) menuPorProducto.putIfAbsent(pid, () => menuItem);
    }

    final productos = datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where((producto) => producto['es_insumo'] != true)
        .toList();

    if (productos.isEmpty) {
      return 'No hay productos registrados.';
    }

    var agregados = 0;
    var yaActivos = 0;
    var omitidos = 0; // quitados a propósito (disponible=false)
    var errores = 0;

    for (final producto in productos) {
      final pid = productoId(producto);
      if (pid == null) continue;

      final menuItem = menuPorProducto[pid];

      // Ya existió en menú y fue quitado → no reactivar
      if (menuItem != null && menuItem['disponible'] == false) {
        omitidos++;
        continue;
      }

      // Ya está activo en el menú
      if (menuItem != null && menuItem['disponible'] != false) {
        yaActivos++;
        continue;
      }

      // Sin fila en menú → agregar por primera vez
      try {
        if (producto['disponibilidad'] != true) {
          await ApiService.put(
            ApiRoutes.productoDisponibilidad(pid),
            {'disponibilidad': true},
          );
        }
        await ApiService.post(ApiRoutes.menu, {
          'producto_id': pid,
          'disponible': true,
        });
        agregados++;
      } catch (_) {
        errores++;
      }
    }

    return '$agregados agregados, $yaActivos ya en menú, '
        '$omitidos omitidos (quitados antes)'
        '${errores > 0 ? ', $errores con error' : ''}';
  }
}
