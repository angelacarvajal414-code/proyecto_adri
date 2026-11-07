import 'api_service.dart';

class ProductoAdminService {
  static Future<List<Map<String, dynamic>>> listarInventario() async {
    final r = await ApiService.get(ApiRoutes.productosInventario);
    final datos = r['productos'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Respuesta del inventario inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<List<Map<String, dynamic>>> listar() async {
    final r = await ApiService.get(ApiRoutes.productos);
    final datos = r['productos'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Respuesta de productos inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<void> crear({
    required String nombre,
    required double precio,
    required String descripcion,
    required int stock,
    required bool disponible,
  }) async {
    await ApiService.post(ApiRoutes.productos, {
      'nombre': nombre,
      'precio': precio,
      'descripcion': descripcion,
      'stock': stock,
      'disponibilidad': disponible,
    });
  }

  static Future<void> crearInventario({
    required String nombre,
    required String descripcion,
    required int stock,
    required int stockMinimo,
  }) async {
    await ApiService.post(ApiRoutes.productos, {
      'nombre': nombre,
      'precio': 0,
      'descripcion': descripcion,
      'stock': stock,
      'stock_minimo': stockMinimo,
      'disponibilidad': false,
    });
  }

  static Future<void> actualizar({
    required int id,
    required String nombre,
    required double precio,
    required String descripcion,
    required int stock,
    required bool disponible,
    int? menuId,
  }) async {
    await ApiService.put(ApiRoutes.producto(id), {
      'nombre': nombre,
      'precio': precio,
      'descripcion': descripcion,
      'disponibilidad': disponible,
    });
    await ApiService.put(ApiRoutes.productoStock(id), {'stock': stock});
    if (menuId != null) {
      await ApiService.put(ApiRoutes.menuItem(menuId), {
        'disponible': disponible,
      });
    }
  }

  static Future<void> actualizarStock(
    dynamic id,
    int stock, {
    int? stockMinimo,
  }) async {
    await ApiService.put(ApiRoutes.producto(id), {
      'stock': stock,
      if (stockMinimo != null) 'stock_minimo': stockMinimo,
    });
  }
}
