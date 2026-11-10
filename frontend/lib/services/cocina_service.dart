import 'api_service.dart';
import 'pedido_estados.dart';

class CocinaService {
  /// Solo pedidos activos de cocina (Pendiente / Preparando).
  /// No incluye Cancelado, Cancelado por cocina, Listo, etc.
  static Future<List<Map<String, dynamic>>> cola() async {
    final respuesta = await ApiService.get(ApiRoutes.pedidos);
    final datos = respuesta['pedidos'] ?? respuesta['data'];
    if (datos is! List) {
      throw const FormatException('Lista de pedidos inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where(_esActivoCocina)
        .toList();
  }

  static bool _esActivoCocina(Map pedido) {
    final e = PedidoEstados.normalizar(pedido['estado']?.toString());
    if (PedidoEstados.esCancelado(e)) return false;
    if (PedidoEstados.esFinal(e)) return false;
    return e == PedidoEstados.pendiente || e == PedidoEstados.preparando;
  }

  /// Detalle + enriquecer ítems con nombre, descripción e imagen del menú.
  static Future<Map<String, dynamic>> detalle(dynamic id) async {
    final r = await ApiService.get(ApiRoutes.pedido(id));
    final p = r['pedido'] ?? r['data'] ?? r;
    if (p is! Map) throw const FormatException('Pedido inválido.');
    final pedido = Map<String, dynamic>.from(p);
    final items = itemsDe(pedido);
    if (items.isEmpty) return pedido;

    final catalogo = await _mapaMenuPorId();
    final enriquecidos = <Map<String, dynamic>>[];
    for (final raw in items) {
      final it = Map<String, dynamic>.from(raw);
      final menuId = int.tryParse(it['menu_id']?.toString() ?? '');
      final cat = menuId != null ? catalogo[menuId] : null;
      if (cat != null) {
        it['nombre'] = cat['nombre'] ?? it['nombre'];
        it['descripcion'] = cat['descripcion'] ?? it['descripcion'];
        it['imagen'] = cat['imagen'] ?? it['imagen'];
        it['precio'] = cat['precio'] ?? it['precio'];
        it['producto_id'] = cat['producto_id'] ?? it['producto_id'];
      }
      enriquecidos.add(it);
    }
    pedido['detalles'] = enriquecidos;
    return pedido;
  }

  static Future<Map<int, Map<String, dynamic>>> _mapaMenuPorId() async {
    final map = <int, Map<String, dynamic>>{};
    try {
      final r = await ApiService.get(ApiRoutes.menu);
      final datos = r['menu'] ?? r['data'];
      if (datos is! List) return map;
      for (final e in datos) {
        if (e is! Map) continue;
        final id = int.tryParse(e['id']?.toString() ?? '');
        if (id == null) continue;
        final prod = e['productos'] is Map
            ? Map<String, dynamic>.from(e['productos'] as Map)
            : null;
        map[id] = {
          'nombre': prod?['nombre'] ?? e['nombre'],
          'descripcion': prod?['descripcion'] ?? e['descripcion'] ?? '',
          'imagen': prod?['imagen'] ?? e['imagen'],
          'precio': prod?['precio'] ?? e['precio'],
          'producto_id': prod?['id_producto'] ?? e['producto_id'],
        };
      }
    } catch (_) {}
    return map;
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
    if (n != null && n.isNotEmpty) return n;
    final prod = item['productos'] ?? item['producto'];
    if (prod is Map && prod['nombre'] != null) return prod['nombre'].toString();
    return 'Producto #${item['menu_id'] ?? '?'}';
  }

  static String descripcionItem(Map item) {
    final d = item['descripcion']?.toString().trim();
    if (d != null && d.isNotEmpty) return d;
    final prod = item['productos'] ?? item['producto'];
    if (prod is Map && prod['descripcion'] != null) {
      return prod['descripcion'].toString();
    }
    return '';
  }

  static String? imagenItem(Map item) {
    final i = item['imagen']?.toString();
    if (i != null && i.isNotEmpty) return i;
    final prod = item['productos'] ?? item['producto'];
    if (prod is Map && prod['imagen'] != null) return prod['imagen'].toString();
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
      final n = a['nombre']?.toString() ?? 'Extra';
      final c = int.tryParse(a['cantidad']?.toString() ?? '1') ?? 1;
      parts.add(c > 1 ? '$n x$c' : n);
    }
    return parts.isEmpty ? null : parts.join(', ');
  }
}
