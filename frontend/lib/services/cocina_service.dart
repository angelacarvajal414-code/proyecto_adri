import 'api_service.dart';
import 'pedido_estados.dart';

class CocinaService {
  static Future<List<Map<String, dynamic>>> cola() async {
    final respuesta = await ApiService.get(ApiRoutes.pedidos);
    final datos = respuesta['pedidos'] ?? respuesta['data'];
    if (datos is! List) {
      throw const FormatException('Lista de pedidos inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where((pedido) {
          final e = PedidoEstados.normalizar(pedido['estado']?.toString());
          return e == PedidoEstados.pendiente || e == PedidoEstados.preparando;
        })
        .toList();
  }

  static Future<Map<String, dynamic>> detalle(dynamic id) async {
    final r = await ApiService.get(ApiRoutes.pedido(id));
    final p = r['pedido'] ?? r['data'] ?? r;
    if (p is Map) return Map<String, dynamic>.from(p);
    throw const FormatException('Pedido inválido.');
  }

  static Future<void> avanzarEstado(dynamic id, String estado) async {
    await ApiService.put(ApiRoutes.pedidoEstado(id), {'estado': estado});
  }

  static Future<void> aceptar(dynamic id) =>
      avanzarEstado(id, PedidoEstados.preparando);

  static Future<void> denegar(dynamic id) =>
      avanzarEstado(id, PedidoEstados.canceladoCocina);

  static Future<void> marcarListo(dynamic id) =>
      avanzarEstado(id, PedidoEstados.listo);

  static dynamic mesaDe(Map pedido) {
    if (pedido['mesas'] is Map) return (pedido['mesas'] as Map)['numero'];
    return pedido['mesa'] ?? pedido['mesa_id'];
  }

  static List<Map<String, dynamic>> itemsDe(Map pedido) {
    final raw = pedido['detalles'] ??
        pedido['detalle_pedido'] ??
        pedido['productos'] ??
        pedido['items'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static String nombreItem(Map item) {
    final n = item['nombre']?.toString().trim();
    if (n != null && n.isNotEmpty && !n.toLowerCase().startsWith('producto')) {
      return n;
    }
    if (n != null && n.isNotEmpty && !RegExp(r'^producto\s*#?\d+$', caseSensitive: false).hasMatch(n)) {
      return n;
    }
    final menu = item['menu'];
    if (menu is Map) {
      final prod = menu['productos'] ?? menu['producto'];
      if (prod is Map && prod['nombre'] != null) {
        return prod['nombre'].toString();
      }
    }
    final prod = item['productos'] ?? item['producto'];
    if (prod is Map && prod['nombre'] != null) {
      return prod['nombre'].toString();
    }
    if (n != null && n.isNotEmpty) return n;
    return 'Producto #${item['menu_id'] ?? item['id'] ?? '?'}';
  }

  static String descripcionItem(Map item) {
    final d = item['descripcion']?.toString().trim();
    if (d != null && d.isNotEmpty) return d;
    final menu = item['menu'];
    if (menu is Map) {
      final prod = menu['productos'] ?? menu['producto'];
      if (prod is Map && prod['descripcion'] != null) {
        return prod['descripcion'].toString();
      }
    }
    final prod = item['productos'] ?? item['producto'];
    if (prod is Map && prod['descripcion'] != null) {
      return prod['descripcion'].toString();
    }
    return '';
  }

  static String? imagenItem(Map item) {
    final i = item['imagen']?.toString();
    if (i != null && i.isNotEmpty) return i;
    final menu = item['menu'];
    if (menu is Map) {
      final prod = menu['productos'] ?? menu['producto'];
      if (prod is Map && prod['imagen'] != null) {
        return prod['imagen'].toString();
      }
    }
    final prod = item['productos'] ?? item['producto'];
    if (prod is Map && prod['imagen'] != null) {
      return prod['imagen'].toString();
    }
    return null;
  }

  static int cantidadItem(Map item) =>
      int.tryParse(item['cantidad']?.toString() ?? '1') ?? 1;

  static String? adicionalesLabel(Map item) {
    final ads = item['adicionales'];
    if (ads is! List || ads.isEmpty) return null;
    final parts = <String>[];
    for (final a in ads) {
      if (a is! Map) continue;
      final n = a['nombre']?.toString() ??
          (a['adicionales'] is Map
              ? (a['adicionales'] as Map)['nombre']?.toString()
              : null) ??
          'Extra';
      final c = int.tryParse(a['cantidad']?.toString() ?? '1') ?? 1;
      parts.add(c > 1 ? '$n x$c' : n);
    }
    if (parts.isEmpty) return null;
    return parts.join(', ');
  }
}
