import 'api_service.dart';
import 'menu_admin_service.dart';

/// Productos a la venta (filas del menú + datos del producto).
class ProductoVentaService {
  static Future<List<Map<String, dynamic>>> listar() async {
    final r = await ApiService.get(ApiRoutes.menu);
    final datos = r['menu'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Respuesta del menú inválida.');
    }
    // Incluye disponibles e inactivos para poder reactivar
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static int? menuId(Map item) =>
      int.tryParse(item['id']?.toString() ?? '');

  static int? productoId(Map item) => MenuAdminService.productoId(item);

  static String nombre(Map item) => MenuAdminService.nombre(item);

  static String precio(Map item) => MenuAdminService.precio(item);

  static String? imagen(Map item) => MenuAdminService.imagen(item);

  static bool visibleEnMenu(Map item) => item['disponible'] != false;

  static int stockDe(Map item) {
    final p = item['productos'];
    if (p is Map) {
      return num.tryParse(p['stock']?.toString() ?? '')?.toInt() ?? 0;
    }
    return num.tryParse(item['stock']?.toString() ?? '')?.toInt() ?? 0;
  }

  /// Alterna visibilidad en el menú (disponible true/false).
  static Future<void> setVisibleEnMenu(int menuId, bool visible) async {
    await ApiService.put(ApiRoutes.menuItem(menuId), {
      'disponible': visible,
    });
  }

  static Future<void> actualizarProducto({
    required int productoId,
    required String nombre,
    required double precio,
    required String descripcion,
    required int stock,
    required bool disponibleProducto,
    int? menuId,
    bool? visibleEnMenu,
  }) async {
    await ApiService.put(ApiRoutes.producto(productoId), {
      'nombre': nombre,
      'precio': precio,
      'descripcion': descripcion,
      'disponibilidad': disponibleProducto,
    });
    await ApiService.put(ApiRoutes.productoStock(productoId), {
      'stock': stock,
    });
    if (menuId != null && visibleEnMenu != null) {
      await ApiService.put(ApiRoutes.menuItem(menuId), {
        'disponible': visibleEnMenu,
      });
    }
  }
}
