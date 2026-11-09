import 'api_service.dart';

class CategoriaService {
  static const tipoProductos = 'productos';
  static const tipoInventario = 'inventario';

  static const tipos = [tipoProductos, tipoInventario];

  static String etiquetaTipo(String? tipo) {
    final t = normalizarTipo(tipo);
    if (t == tipoInventario) return 'Inventario (insumos)';
    return 'Gestión de productos';
  }

  static String normalizarTipo(String? tipo) {
    final t = (tipo ?? tipoProductos).toLowerCase().trim();
    if (t.contains('insum') || t.contains('invent')) return tipoInventario;
    return tipoProductos;
  }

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

  /// Solo categorías del tipo indicado (productos | inventario).
  static Future<List<Map<String, dynamic>>> listarPorTipo(String tipo) async {
    final t = normalizarTipo(tipo);
    final todas = await listar();
    return todas.where((c) => tipoDe(c) == t).toList();
  }

  static int? idDe(Map c) {
    final id = c['id'] ?? c['id_categoria'] ?? c['categoria_id'];
    return int.tryParse(id?.toString() ?? '');
  }

  static String nombreDe(Map c) =>
      c['nombre']?.toString().trim().isNotEmpty == true
          ? c['nombre'].toString().trim()
          : 'Categoría';

  static String tipoDe(Map c) => normalizarTipo(c['tipo']?.toString());

  static Future<void> crear({
    required String nombre,
    required String tipo,
  }) async {
    await ApiService.post(ApiRoutes.categorias, {
      'nombre': nombre,
      'tipo': normalizarTipo(tipo),
    });
  }

  static Future<void> actualizar({
    required int id,
    required String nombre,
    required String tipo,
  }) async {
    await ApiService.put(ApiRoutes.categoria(id), {
      'nombre': nombre,
      'tipo': normalizarTipo(tipo),
    });
  }

  static Future<void> eliminar(int id) async {
    await ApiService.delete(ApiRoutes.categoria(id));
  }
}
