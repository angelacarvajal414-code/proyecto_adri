import '../services/api_service.dart';
import '../components/pedido_estados.dart';

/// Cola de cocina: pedidos no entregados ni cancelados.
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
          final estado = (pedido['estado']?.toString() ?? '').toLowerCase();
          return !estado.contains('entreg') && !estado.contains('cancel');
        })
        .toList();
  }

  static Future<void> avanzarEstado(dynamic id, String estado) async {
    await ApiService.put(ApiRoutes.pedidoEstado(id), {'estado': estado});
  }

  static String? siguiente(String estadoActual) {
    return PedidoEstados.siguiente(estadoActual);
  }

  static dynamic mesaDe(Map pedido) {
    if (pedido['mesas'] is Map) return (pedido['mesas'] as Map)['numero'];
    return pedido['mesa'];
  }
}
