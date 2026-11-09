import 'api_service.dart';
import 'carrito_service.dart';
import 'pedido_estados.dart';

class PedidoClienteService {
  static Future<Map<String, dynamic>> crear({
    required List<CarritoItem> items,
    required String mesaId,
  }) async {
    final respuesta = await ApiService.post(ApiRoutes.pedidos, {
      'productos': items
          .map(
            (item) => {
              'menu_id': item.menuId,
              'cantidad': item.cantidad,
              'adicionales': item.adicionales.map((a) => a.toJson()).toList(),
            },
          )
          .toList(),
      'mesa_id': mesaId,
    });
    final pedido = respuesta['pedido'];
    if (pedido is Map) return Map<String, dynamic>.from(pedido);
    return Map<String, dynamic>.from(respuesta);
  }

  static Future<List<Map<String, dynamic>>> misPedidos() async {
    final r = await ApiService.get(ApiRoutes.misPedidos);
    final datos = r['pedidos'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Lista de pedidos inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<Map<String, dynamic>> detalle(dynamic id) async {
    final r = await ApiService.get(ApiRoutes.pedido(id));
    final p = r['pedido'] ?? r['data'] ?? r;
    if (p is Map) return Map<String, dynamic>.from(p);
    throw const FormatException('Pedido inválido.');
  }

  /// Cancela un pedido pendiente. Estado queda "Cancelado" para todos.
  static Future<Map<String, dynamic>> cancelar(dynamic id) async {
    final r = await ApiService.put(ApiRoutes.pedidoEstado(id), {
      'estado': PedidoEstados.cancelado,
    });
    final p = r['pedido'] ?? r['data'];
    if (p is Map) return Map<String, dynamic>.from(p);
    return Map<String, dynamic>.from(r);
  }

  static Future<Map<String, dynamic>> reportarRetraso({
    required Object orderId,
    required Object userId,
    required String message,
  }) {
    return ApiService.post(ApiRoutes.reportarRetraso, {
      'order_id': orderId,
      'user_id': userId,
      'message': message,
    });
  }
}
