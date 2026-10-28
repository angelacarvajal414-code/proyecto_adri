import 'api_service.dart';
import 'pedido_estados.dart';

class MeseroService {
  /// Estados de mesa alineados al backend (crear usa "Libre").
  static const estadosMesa = ['Libre', 'Ocupada', 'Reservada'];

  static Future<List<Map<String, dynamic>>> listarMesas() async {
    final r = await ApiService.get(ApiRoutes.mesas);
    final datos = r['mesas'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Lista de mesas inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<void> cambiarEstadoMesa(dynamic id, String estado) async {
    await ApiService.put(ApiRoutes.mesa(id), {'estado': estado});
  }

  static Future<void> crearMesa(int numero) async {
    await ApiService.post(ApiRoutes.mesas, {
      'numero': numero,
      'estado': 'Libre',
    });
  }

  static Future<List<Map<String, dynamic>>> listarPedidos() async {
    final r = await ApiService.get(ApiRoutes.pedidos);
    final datos = r['pedidos'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Lista de pedidos inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  /// Pedidos activos para servir (no entregados ni cancelados).
  static Future<List<Map<String, dynamic>>> pedidosActivos() async {
    final todos = await listarPedidos();
    return todos.where((p) {
      final e = (p['estado']?.toString() ?? '').toLowerCase();
      return !e.contains('entreg') && !e.contains('cancel');
    }).toList();
  }

  static Future<void> cambiarEstadoPedido(dynamic id, String estado) async {
    await ApiService.put(ApiRoutes.pedidoEstado(id), {'estado': estado});
  }

  static String? siguienteEstadoPedido(String actual) {
    return PedidoEstados.siguiente(actual);
  }

  static ColorLabel colorEstadoMesa(String estado) {
    final s = estado.toLowerCase();
    if (s.contains('ocup')) return ColorLabel.ocupada;
    if (s.contains('reserv')) return ColorLabel.reservada;
    return ColorLabel.libre;
  }
}

enum ColorLabel { libre, ocupada, reservada }
