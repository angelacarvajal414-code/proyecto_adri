import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_service.dart';
import 'menu_admin_service.dart';
import 'session_service.dart';

class ProductoVentaService {
  static Future<List<Map<String, dynamic>>> listar() async {
    final r = await ApiService.get(ApiRoutes.menu);
    final datos = r['menu'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Respuesta del menú inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where(_noEliminado)
        .toList();
  }

  static bool _noEliminado(Map e) {
    final p = e['productos'];
    final esInsumo =
        (p is Map ? p['es_insumo'] : null) ?? e['es_insumo'];
    return _valorBooleano(esInsumo) != true;
  }

  static bool? _valorBooleano(dynamic valor) {
    if (valor is bool) return valor;
    if (valor is num) {
      if (valor == 1) return true;
      if (valor == 0) return false;
    }
    if (valor is String) {
      switch (valor.trim().toLowerCase()) {
        case 'true':
        case '1':
          return true;
        case 'false':
        case '0':
          return false;
      }
    }
    return null;
  }

  static int? menuId(Map item) => int.tryParse(item['id']?.toString() ?? '');
  static int? productoId(Map item) => MenuAdminService.productoId(item);
  static String nombre(Map item) => MenuAdminService.nombre(item);
  static String precio(Map item) => MenuAdminService.precio(item);
  static String? imagen(Map item) => MenuAdminService.imagen(item);
  static bool visibleEnMenu(Map item) {
    final producto = item['productos'];
    final disponibilidadProducto =
        producto is Map ? producto['disponibilidad'] : null;
    return (_valorBooleano(item['disponible']) ?? true) &&
        (_valorBooleano(disponibilidadProducto) ?? true);
  }

  static int? categoriaIdDe(Map? item) {
    if (item == null) return null;
    final p = item['productos'];
    final map = p is Map ? Map<String, dynamic>.from(p) : item;
    final raw = map['categoria_id'] ??
        map['id_categoria'] ??
        item['categoria_id'] ??
        (map['categoria'] is Map ? map['categoria']['id'] : null) ??
        (item['categoria'] is Map ? item['categoria']['id'] : null);
    return int.tryParse(raw?.toString() ?? '');
  }

  static int stockDe(Map item) {
    final p = item['productos'];
    if (p is Map) {
      return num.tryParse(p['stock']?.toString() ?? '')?.toInt() ?? 0;
    }
    return num.tryParse(item['stock']?.toString() ?? '')?.toInt() ?? 0;
  }

  static Future<bool> setVisibleEnMenu(int menuId, bool visible) async {
    final response = await ApiService.put(
      ApiRoutes.menuItem(menuId),
      {'disponible': visible},
    );
    final menu = response['menu'];
    if (menu is! Map) {
      throw const FormatException(
        'El servidor no confirmó el cambio de visibilidad.',
      );
    }
    final estadoGuardado = _valorBooleano(menu['disponible']);
    if (estadoGuardado == null || estadoGuardado != visible) {
      throw const FormatException(
        'La visibilidad guardada no coincide con el cambio solicitado.',
      );
    }
    final producto = menu['productos'];
    final disponibilidadProducto =
        producto is Map ? _valorBooleano(producto['disponibilidad']) : null;
    if (disponibilidadProducto != visible) {
      throw const FormatException(
        'La disponibilidad del producto no coincide con el cambio solicitado.',
      );
    }
    return estadoGuardado;
  }

  static Future<String> eliminarDeVenta({
    required int menuId,
    int? productoId,
  }) async {
    final msg = await MenuAdminService.quitarDelMenu(menuId);
    if (productoId != null) {
      try {
        await ApiService.put(ApiRoutes.productoDisponibilidad(productoId), {
          'disponibilidad': false,
        });
      } catch (_) {}
    }
    return msg;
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
    int? categoriaId,
    Uint8List? imagenBytes,
    String imagenNombre = 'foto.jpg',
  }) async {
    if (imagenBytes != null && imagenBytes.isNotEmpty) {
      await _putMultipart(
        productoId: productoId,
        nombre: nombre,
        precio: precio,
        descripcion: descripcion,
        stock: stock,
        disponible: disponibleProducto,
        categoriaId: categoriaId,
        imagenBytes: imagenBytes,
        imagenNombre: imagenNombre,
      );
    } else {
      final body = <String, dynamic>{
        'nombre': nombre,
        'precio': precio,
        'descripcion': descripcion,
        'disponibilidad': disponibleProducto,
        if (categoriaId != null) 'categoria_id': categoriaId,
      };
      await ApiService.put(ApiRoutes.producto(productoId), body);
      await ApiService.put(ApiRoutes.productoStock(productoId), {
        'stock': stock,
      });
    }
    if (menuId != null) {
      final menuBody = <String, dynamic>{};
      if (visibleEnMenu != null) menuBody['disponible'] = visibleEnMenu;
      if (categoriaId != null) menuBody['categoria_id'] = categoriaId;
      if (menuBody.isNotEmpty) {
        await ApiService.put(ApiRoutes.menuItem(menuId), menuBody);
      }
    }
  }

  static Future<void> _putMultipart({
    required int productoId,
    required String nombre,
    required double precio,
    required String descripcion,
    required int stock,
    required bool disponible,
    int? categoriaId,
    required Uint8List imagenBytes,
    required String imagenNombre,
  }) async {
    final uri =
        Uri.parse('${ApiService.baseUrl}${ApiRoutes.producto(productoId)}');
    final req = http.MultipartRequest('PUT', uri);
    final token = SessionService.instancia.token;
    if (token != null && token.isNotEmpty) {
      req.headers['Authorization'] = 'Bearer $token';
    }
    req.fields['nombre'] = nombre;
    req.fields['precio'] = '$precio';
    req.fields['descripcion'] = descripcion;
    req.fields['stock'] = '$stock';
    req.fields['disponibilidad'] = '$disponible';
    if (categoriaId != null) req.fields['categoria_id'] = '$categoriaId';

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
          'Error al actualizar (${streamed.statusCode})';
      throw ApiException(msg, statusCode: streamed.statusCode);
    }
  }
}
