import 'api_service.dart';

class ResenaClienteService {
  static Future<List<Map<String, dynamic>>> porProducto(int productoId) async {
    final r = await ApiService.get(ApiRoutes.resenasProducto(productoId));
    final datos = r['resenas'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Lista de reseñas inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<void> crear({
    required int productoId,
    required int calificacion,
    required String comentario,
  }) async {
    await ApiService.post(ApiRoutes.resenas, {
      'producto_id': productoId,
      'calificacion': calificacion,
      'comentario': comentario,
    });
  }

  static Future<void> actualizar({
    required dynamic id,
    required int calificacion,
    required String comentario,
  }) async {
    await ApiService.put(ApiRoutes.resena(id), {
      'calificacion': calificacion,
      'comentario': comentario,
    });
  }
}
