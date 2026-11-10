import 'api_service.dart';

class CategoriaService {
  /// Platos/bebidas: menú y gestión de productos.
  static const tipoProductos = 'productos';

  /// Extras al crear/pedir un producto.
  static const tipoAdicionales = 'adicionales';

  /// Inventario de insumos (solo admin).
  static const tipoInsumos = 'insumos';

  /// Alias legado (antes se usaba "inventario").
  static const tipoInventario = tipoInsumos;

  static const tipos = [tipoProductos, tipoAdicionales, tipoInsumos];

  static String etiquetaTipo(String? tipo) {
    final t = normalizarTipo(tipo);
    if (t == tipoAdicionales) return 'Adicionales';
    if (t == tipoInsumos) return 'Insumos';
    return 'Productos (platos)';
  }

  static String normalizarTipo(String? tipo) {
    final t = (tipo ?? tipoProductos).toLowerCase().trim();
    if (t.contains('adicion') || t.contains('extra')) return tipoAdicionales;
    if (t.contains('insum') || t.contains('invent')) return tipoInsumos;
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

  /// Solo categorías del tipo indicado.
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
