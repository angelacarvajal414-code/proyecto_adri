import 'api_service.dart';
import 'pedido_estados.dart';

/// Cola de cocina: pendientes de aceptar y en preparación.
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

  /// Aceptar → en preparación (Preparando).
  static Future<void> aceptar(dynamic id) =>
      avanzarEstado(id, PedidoEstados.preparando);

  /// Denegar → Cancelado.
  static Future<void> denegar(dynamic id) =>
      avanzarEstado(id, PedidoEstados.cancelado);

  /// Listo para que el mesero retire.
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
    final prod = item['productos'] ?? item['producto'] ?? item['menu'];
    if (prod is Map && prod['nombre'] != null) {
      return prod['nombre'].toString();
    }
    return item['nombre']?.toString() ?? 'Producto';
  }

  static int cantidadItem(Map item) =>
      int.tryParse(item['cantidad']?.toString() ?? '1') ?? 1;
}
