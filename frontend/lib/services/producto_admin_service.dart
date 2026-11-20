import 'dart:typed_data';

import 'api_service.dart';
import 'producto_admin_helpers.dart';
import 'producto_multipart.dart';

export 'producto_admin_helpers.dart';
class ProductoAdminService {
  static int stockDe(Map p) => ProductoAdminHelpers.stockDe(p);
  static int stockMinimoDe(Map p) => ProductoAdminHelpers.stockMinimoDe(p);
  static bool stockBajo(Map p) => ProductoAdminHelpers.stockBajo(p);
  static String nombreDe(Map p) => ProductoAdminHelpers.nombreDe(p);
  static List<Map<String, dynamic>> filtrarInventario({
    required List<Map<String, dynamic>> productos,
    required int pestana,
    required int? categoriaId,
    required String? nombreCategoria,
  }) =>
      ProductoAdminHelpers.filtrarInventario(
        productos: productos,
        pestana: pestana,
        categoriaId: categoriaId,
        nombreCategoria: nombreCategoria,
      );
  static bool perteneceCategoria(Map p, int? categoriaId, String? nombreCat) =>
      ProductoAdminHelpers.perteneceCategoria(p, categoriaId, nombreCat);

  static Future<List<Map<String, dynamic>>> listarInventario() async {
    final r = await ApiService.get(ApiRoutes.productosInventario);
    final datos = r['productos'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Respuesta del inventario inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where((p) => p['es_insumo'] == true)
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

  static Future<void> eliminar(int id) async {
    await ApiService.delete(ApiRoutes.producto(id));
  }

  static Future<void> crear({
    required String nombre,
    required double precio,
    required String descripcion,
    required int stock,
    required bool disponible,
    int? categoriaId,
    Uint8List? imagenBytes,
    String imagenNombre = 'foto.jpg',
  }) async {
    final fields = <String, dynamic>{
      'nombre': nombre,
      'precio': precio,
      'descripcion': descripcion,
      'stock': stock,
      'disponibilidad': disponible,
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
        'precio': '$precio',
        'descripcion': descripcion,
        'stock': '$stock',
        'disponibilidad': '$disponible',
        if (categoriaId != null) 'categoria_id': '$categoriaId',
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
      'es_insumo': true,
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
        'es_insumo': 'true',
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
    int? categoriaId,
    Uint8List? imagenBytes,
    String imagenNombre = 'foto.jpg',
  }) async {
    final body = <String, dynamic>{
      'nombre': nombre,
      'precio': precio,
      'descripcion': descripcion,
      'disponibilidad': disponible,
      if (categoriaId != null) 'categoria_id': categoriaId,
    };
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
          if (categoriaId != null) 'categoria_id': '$categoriaId',
        },
        imagenBytes: imagenBytes,
        imagenNombre: imagenNombre,
      );
    } else {
      await ApiService.put(ApiRoutes.producto(id), body);
      await ApiService.put(ApiRoutes.productoStock(id), {'stock': stock});
    }
    if (menuId != null) {
      await ApiService.put(ApiRoutes.menuItem(menuId), {
        'disponible': disponible,
      });
    }
  }

  static Future<void> actualizarStock(dynamic id, int stock, {int? stockMinimo}) async {
    try {
      await ApiService.put(ApiRoutes.productoStock(id), {'stock': stock});
    } on ApiException {
      final fields = <String, dynamic>{'stock': stock};
      if (stockMinimo != null) fields['stock_minimo'] = stockMinimo;
      await ApiService.put(ApiRoutes.producto(id), fields);
      return;
    }
    if (stockMinimo != null) {
      try {
        await ApiService.put(ApiRoutes.producto(id), {'stock_minimo': stockMinimo});
      } catch (_) {}
    }
  }
}
