import 'dart:typed_data';

import 'api_service.dart';
import 'producto_multipart.dart';

class AdicionalService {
  static Future<List<Map<String, dynamic>>> listar({int? categoriaId}) async {
    final r = await ApiService.get(ApiRoutes.adicionales);
    final datos = r['adicionales'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Respuesta de adicionales inválida.');
    }
    final items = datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    if (categoriaId == null) return items;
    return items.where((item) {
      final id = int.tryParse(
        (item['categoria_id'] ?? item['categoria']?['id'] ?? '').toString(),
      );
      return id == categoriaId;
    }).toList();
  }

  static Future<void> crear({
    required String nombre,
    required double precio,
    required String descripcion,
    required int stock,
    int? categoriaId,
    Uint8List? imagenBytes,
    String imagenNombre = 'foto.jpg',
  }) async {
    final fields = <String, dynamic>{
      'nombre': nombre,
      'precio': precio,
      'descripcion': descripcion,
      'stock': stock,
      ...(categoriaId == null
          ? const <String, dynamic>{}
          : <String, dynamic>{'categoria_id': categoriaId}),
    };
    if (imagenBytes == null || imagenBytes.isEmpty) {
      await ApiService.post(ApiRoutes.adicionales, fields);
    } else {
      await ProductoMultipart.enviar(
        method: 'POST',
        path: ApiRoutes.adicionales,
        fields: {
          'nombre': nombre,
          'precio': '$precio',
          'descripcion': descripcion,
          'stock': '$stock',
          ...(categoriaId == null
              ? const <String, String>{}
              : <String, String>{'categoria_id': '$categoriaId'}),
        },
        imagenBytes: imagenBytes,
        imagenNombre: imagenNombre,
      );
    }
  }

  static Future<void> actualizar({
    required int id,
    required String nombre,
    required double precio,
    required String descripcion,
    required int stock,
    int? categoriaId,
    Uint8List? imagenBytes,
    String imagenNombre = 'foto.jpg',
  }) async {
    if (imagenBytes != null && imagenBytes.isNotEmpty) {
      await ProductoMultipart.enviar(
        method: 'PUT',
        path: ApiRoutes.adicional(id),
        fields: {
          'nombre': nombre,
          'precio': '$precio',
          'descripcion': descripcion,
          'stock': '$stock',
          ...(categoriaId == null
              ? const <String, String>{}
              : <String, String>{'categoria_id': '$categoriaId'}),
        },
        imagenBytes: imagenBytes,
        imagenNombre: imagenNombre,
      );
    } else {
      await ApiService.put(ApiRoutes.adicional(id), {
        'nombre': nombre,
        'precio': precio,
        'descripcion': descripcion,
        'stock': stock,
        ...(categoriaId == null
            ? const <String, dynamic>{}
            : <String, dynamic>{'categoria_id': categoriaId}),
      });
    }
  }

  static Future<void> eliminar(int id) async {
    await ApiService.delete(ApiRoutes.adicional(id));
  }
}
