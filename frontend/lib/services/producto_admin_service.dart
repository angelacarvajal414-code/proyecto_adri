import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_service.dart';
import 'session_service.dart';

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

  static bool perteneceCategoria(Map p, int? categoriaId, String? nombreCat) {
    if (categoriaId == null && (nombreCat == null || nombreCat.isEmpty)) {
      return true;
    }
    final pid = int.tryParse(
      (p['categoria_id'] ?? p['id_categoria'] ?? p['categoriaId'])
              ?.toString() ??
          '',
    );
    if (categoriaId != null && pid != null) return pid == categoriaId;
    final pNombre =
        (p['categoria'] ?? p['categoria_nombre'] ?? p['nombre_categoria'])
            ?.toString()
            .trim()
            .toLowerCase();
    if (nombreCat != null && pNombre != null && pNombre.isNotEmpty) {
      return pNombre == nombreCat.toLowerCase();
    }
    if (pid == null && (pNombre == null || pNombre.isEmpty)) return true;
    return false;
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
    Uint8List? imagenBytes,
    String imagenNombre = 'foto.jpg',
  }) async {
    if (imagenBytes == null || imagenBytes.isEmpty) {
      await ApiService.post(ApiRoutes.productos, {
        'nombre': nombre,
        'precio': 0,
        'descripcion': descripcion,
        'stock': stock,
        'stock_minimo': stockMinimo,
        'disponibilidad': false,
      });
      return;
    }

    final uri = Uri.parse('${ApiService.baseUrl}${ApiRoutes.productos}');
    final req = http.MultipartRequest('POST', uri);
    final token = SessionService.instancia.token;
    if (token != null && token.isNotEmpty) {
      req.headers['Authorization'] = 'Bearer $token';
    }
    req.fields['nombre'] = nombre;
    req.fields['precio'] = '0';
    req.fields['descripcion'] = descripcion;
    req.fields['stock'] = '$stock';
    req.fields['stock_minimo'] = '$stockMinimo';
    req.fields['disponibilidad'] = 'false';

    final lower = imagenNombre.toLowerCase();
    final mime = lower.endsWith('.png')
        ? MediaType('image', 'png')
        : lower.endsWith('.webp')
            ? MediaType('image', 'webp')
            : MediaType('image', 'jpeg');

    req.files.add(http.MultipartFile.fromBytes(
      'imagen',
      imagenBytes,
      filename: imagenNombre,
      contentType: mime,
    ));

    final streamed = await req.send().timeout(const Duration(seconds: 60));
    final body = await streamed.stream.bytesToString();
    Map<String, dynamic> decoded = {};
    try {
      if (body.isNotEmpty) {
        decoded = jsonDecode(body) as Map<String, dynamic>;
      }
    } catch (_) {}
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      final msg = decoded['error']?.toString() ??
          decoded['mensaje']?.toString() ??
          'Error al subir el artículo (${streamed.statusCode})';
      throw ApiException(msg, statusCode: streamed.statusCode);
    }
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

  /// Actualiza stock vía PUT /api/productos/:id/stock (endpoint dedicado).
  /// Si falla, intenta PUT /api/productos/:id con campo stock.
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
