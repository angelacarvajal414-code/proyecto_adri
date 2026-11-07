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

  static DateTime? fechaDe(Map pedido) {
    final raw = pedido['fecha'] ?? pedido['created_at'] ?? pedido['updated_at'];
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString());
  }

  static bool coincideFecha(
    Map pedido, {
    int? anio,
    int? mes,
    int? dia,
  }) {
    final f = fechaDe(pedido);
    if (f == null) return anio == null && mes == null && dia == null;
    if (anio != null && f.year != anio) return false;
    if (mes != null && f.month != mes) return false;
    if (dia != null && f.day != dia) return false;
    return true;
  }

  static Future<({List<Map<String, dynamic>> pedidos, double total})>
      historialVentas({int? anio, int? mes, int? dia}) async {
    final todos = await listarTodos();
    final entregados = todos
        .where((p) => PedidoEstados.esEntregado(p['estado']?.toString() ?? ''))
        .where((p) => coincideFecha(p, anio: anio, mes: mes, dia: dia))
        .toList();
    final total = entregados.fold<double>(0, (s, p) {
      return s + (double.tryParse(p['total']?.toString() ?? '') ?? 0);
    });
    return (pedidos: entregados, total: total);
  }

  /// Top 5 productos por cantidad en pedidos entregados (filtrados).
  static List<({String nombre, int cantidad, double monto})> top5Productos(
    List<Map<String, dynamic>> pedidos,
  ) {
    final map = <String, ({int cantidad, double monto})>{};
    for (final p in pedidos) {
      final detalles = p['detalles'] ??
          p['detalle_pedido'] ??
          p['productos'] ??
          p['items'];
      if (detalles is! List) continue;
      for (final d in detalles) {
        if (d is! Map) continue;
        final m = Map<String, dynamic>.from(d);
        final prod = m['productos'] ?? m['producto'] ?? m['menu'];
        String nombre = 'Producto';
        if (prod is Map) {
          nombre = prod['nombre']?.toString() ?? nombre;
        } else {
          nombre = m['nombre']?.toString() ?? nombre;
        }
        final cant = int.tryParse(m['cantidad']?.toString() ?? '1') ?? 1;
        final precio = double.tryParse(
              m['precio']?.toString() ??
                  m['subtotal']?.toString() ??
                  (prod is Map ? prod['precio']?.toString() : null) ??
                  '0',
            ) ??
            0;
        final prev = map[nombre];
        if (prev == null) {
          map[nombre] = (cantidad: cant, monto: precio * cant);
        } else {
          map[nombre] = (
            cantidad: prev.cantidad + cant,
            monto: prev.monto + precio * cant,
          );
        }
      }
    }
    final ranked = map.entries.toList()
      ..sort((a, b) => b.value.cantidad.compareTo(a.value.cantidad));
    return ranked
        .take(5)
        .map((e) => (
              nombre: e.key,
              cantidad: e.value.cantidad,
              monto: e.value.monto,
            ))
        .toList();
  }
}
