import 'api_service.dart';
import 'pedido_estados.dart';

class PedidoAdminService {
  static Future<List<Map<String, dynamic>>> listarTodos() async {
    final respuesta = await ApiService.get(ApiRoutes.pedidos);
    final datos = respuesta['pedidos'] ?? respuesta['data'];
    if (datos is! List) {
      throw const FormatException('Lista de pedidos inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<void> cambiarEstado(dynamic id, String estado) async {
    await ApiService.put(ApiRoutes.pedidoEstado(id), {'estado': estado});
  }

  static Future<({List<Map<String, dynamic>> pedidos, double total})>
      historialVentas() async {
    final todos = await listarTodos();
    final entregados = todos
        .where((p) => PedidoEstados.esEntregado(p['estado']?.toString() ?? ''))
        .toList();
    final total = entregados.fold<double>(0, (s, p) {
      return s + (double.tryParse(p['total']?.toString() ?? '') ?? 0);
    });
    return (pedidos: entregados, total: total);
  }
}
