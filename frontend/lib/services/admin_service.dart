import 'api_service.dart';

class AdminResumen {
  const AdminResumen({
    this.pedidos,
    this.usuarios,
    this.productos,
  });

  final int? pedidos;
  final int? usuarios;
  final int? productos;
}

/// Datos agregados del panel administrador.
class AdminService {
  static List<dynamic>? _asList(Map<String, dynamic> r, String key) {
    final v = r[key] ?? r['data'];
    return v is List ? v : null;
  }

  static Future<AdminResumen> cargarResumen() async {
    final results = await Future.wait<Map<String, dynamic>>([
      ApiService.get(ApiRoutes.pedidos),
      ApiService.get(ApiRoutes.usuarios),
      ApiService.get(ApiRoutes.productos),
    ]);

    return AdminResumen(
      pedidos: _asList(results[0], 'pedidos')?.length,
      usuarios: _asList(results[1], 'usuarios')?.length,
      productos: _asList(results[2], 'productos')?.length,
    );
  }
}
