import 'dart:typed_data';
import 'api_service.dart';
import 'producto_multipart.dart';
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
  static int stockDe(Map p) =>
      num.tryParse(p['stock']?.toString() ?? '')?.toInt() ?? 0;
  static int stockMinimoDe(Map p) =>
      num.tryParse(p['stock_minimo']?.toString() ?? '')?.toInt() ?? 5;
  static bool stockBajo(Map p) => stockDe(p) <= stockMinimoDe(p);
  static String nombreDe(Map p) {
    final raw = p['nombre']?.toString().trim();
    if (raw != null && raw.isNotEmpty) return raw;
    return 'Sin nombre';
  }
  /// Filtra por categoría de insumos. Sin filtro → todos.
  static bool perteneceCategoria(Map p, int? categoriaId, String? nombreCat) {
    if (categoriaId == null && (nombreCat == null || nombreCat.isEmpty)) {
      return true;
    }
    final pid = int.tryParse(
      (p['categoria_id'] ?? p['id_categoria'] ?? p['categoriaId'])
              ?.toString() ??
          '',
    );
    if (categoriaId != null) return pid == categoriaId;
    final pNombre =
        (p['categoria'] ?? p['categoria_nombre'] ?? p['nombre_categoria'])
            ?.toString()
            .trim()
            .toLowerCase();
    if (nombreCat != null && pNombre != null && pNombre.isNotEmpty) {
      return pNombre == nombreCat.toLowerCase();
    }
    return false;
  }
  static Future<void> crear({
    required String nombre,
    required double precio,
    required String descripcion,
    required int stock,
    required bool disponible,
    Uint8List? imagenBytes,
    String imagenNombre = 'foto.jpg',
  }) async {
    if (imagenBytes == null || imagenBytes.isEmpty) {
      await ApiService.post(ApiRoutes.productos, {
        'nombre': nombre,
        'precio': precio,
        'descripcion': descripcion,
        'stock': stock,
        'disponibilidad': disponible,
      });
      return;
    }
    await ProductoMultipart.enviar(
      method: 'POST',
      path: ApiRoutes.productos,
      fields: {
        'nombre': nombre,
        'precio': '$precio',
        'descripcion': descripcion,
        'stock': '$stock',
        'disponibilidad': '$disponible',
      },
      imagenBytes: imagenBytes,
      imagenNombre: imagenNombre,
    );
  }
  static Future<void> crearInventario({
    required String nombre,
    required String descripcion,
    required int stock,
    required int stockMinimo,
    int? categoriaId,
    Uint8List? imagenBytes,
    String imagenNombre = 'foto.jpg',
  }) async {
    final fields = <String, dynamic>{
      'nombre': nombre,
      'precio': 0,
      'descripcion': descripcion,
      'stock': stock,
      'stock_minimo': stockMinimo,
      'disponibilidad': false,
      if (categoriaId != null) 'categoria_id': categoriaId,
    };
    if (imagenBytes == null || imagenBytes.isEmpty) {
      await ApiService.post(ApiRoutes.productos, fields);
      return;
    }
    await ProductoMultipart.enviar(
      method: 'POST',
      path: ApiRoutes.productos,
      fields: {
        'nombre': nombre,
        'precio': '0',
        'descripcion': descripcion,
        'stock': '$stock',
        'stock_minimo': '$stockMinimo',
        'disponibilidad': 'false',
        if (categoriaId != null) 'categoria_id': '$categoriaId',
      },
      imagenBytes: imagenBytes,
      imagenNombre: imagenNombre,
    );
  }
  static Future<void> actualizar({
    required int id,
    required String nombre,
    required double precio,
    required String descripcion,
    required int stock,
    required bool disponible,
    int? menuId,
    Uint8List? imagenBytes,
    String imagenNombre = 'foto.jpg',
  }) async {
    if (imagenBytes != null && imagenBytes.isNotEmpty) {
      await ProductoMultipart.enviar(
        method: 'PUT',
        path: ApiRoutes.producto(id),
        fields: {
          'nombre': nombre,
          'precio': '$precio',
          'descripcion': descripcion,
          'stock': '$stock',
          'disponibilidad': '$disponible',
        },
        imagenBytes: imagenBytes,
        imagenNombre: imagenNombre,
      );
    } else {
      await ApiService.put(ApiRoutes.producto(id), {
        'nombre': nombre,
        'precio': precio,
        'descripcion': descripcion,
        'disponibilidad': disponible,
      });
      await ApiService.put(ApiRoutes.productoStock(id), {'stock': stock});
    }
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
    try {
      await ApiService.put(ApiRoutes.productoStock(id), {'stock': stock});
    } on ApiException {
      await ApiService.put(ApiRoutes.producto(id), {
        'stock': stock,
        if (stockMinimo != null) 'stock_minimo': stockMinimo,
      });
      return;
    }
    if (stockMinimo != null) {
      try {
        await ApiService.put(ApiRoutes.producto(id), {
          'stock_minimo': stockMinimo,
        });
      } catch (_) {}
    }
  }
}
