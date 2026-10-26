import 'api_service.dart';

class MenuClienteService {
  static Future<List<Map<String, dynamic>>> disponibles() async {
    final respuesta = await ApiService.get(ApiRoutes.menuDisponibles);
    final datos = respuesta['menu'] ?? respuesta['data'];
    if (datos is! List) {
      throw const FormatException('La respuesta del menú no es válida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static String nombre(Map item) {
    final p = item['productos'];
    if (p is Map) return p['nombre']?.toString() ?? 'Producto';
    return item['nombre']?.toString() ?? 'Producto';
  }

  static String precioLabel(Map item) {
    final p = item['productos'];
    final v = p is Map ? p['precio'] : item['precio'];
    final n = double.tryParse(v?.toString() ?? '');
    return n == null ? '—' : '\$${n.toStringAsFixed(0)} COP';
  }

  static String? imagen(Map item) {
    final p = item['productos'];
    if (p is Map) return p['imagen']?.toString();
    return item['imagen']?.toString();
  }

  static bool disponible(Map item) {
    final d = item['disponible'];
    if (d is bool) return d;
    if (d is num) return d != 0;
    return true;
  }

  static int? productoId(Map item) {
    final p = item['productos'];
    final id = p is Map
        ? (p['id_producto'] ?? p['id'])
        : (item['id_producto'] ?? item['producto_id'] ?? item['id']);
    return int.tryParse(id?.toString() ?? '');
  }
}
