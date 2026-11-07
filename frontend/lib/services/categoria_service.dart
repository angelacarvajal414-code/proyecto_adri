import 'api_service.dart';

class CategoriaService {
  static Future<List<Map<String, dynamic>>> listar() async {
    final r = await ApiService.get(ApiRoutes.categorias);
    final datos = r['categorias'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Lista de categorías inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static int? idDe(Map c) {
    final id = c['id'] ?? c['id_categoria'] ?? c['categoria_id'];
    return int.tryParse(id?.toString() ?? '');
  }

  static String nombreDe(Map c) =>
      c['nombre']?.toString().trim().isNotEmpty == true
          ? c['nombre'].toString().trim()
          : 'Categoría';
}
