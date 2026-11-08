import 'api_service.dart';

class UsuarioAdminService {
  /// Roles asignables al crear/editar (sin administrador).
  static const rolesAsignables = ['cliente', 'mesero', 'cocina'];

  static const roles = ['cliente', 'mesero', 'cocina', 'administrador'];

  static String normalizarRol(String? rol) {
    final r = (rol ?? 'cliente').toLowerCase().trim();
    if (r == 'admin') return 'administrador';
    if (r == 'cocinero') return 'cocina';
    if (roles.contains(r)) return r;
    return 'cliente';
  }

  static String rolParaActualizar(String? rol) {
    final r = normalizarRol(rol);
    if (r == 'administrador') return 'cliente';
    if (rolesAsignables.contains(r)) return r;
    return 'cliente';
  }

  static Future<List<Map<String, dynamic>>> listar() async {
    final r = await ApiService.get(ApiRoutes.usuarios);
    final datos = r['usuarios'] ?? r['data'];
    if (datos is! List) {
      throw const FormatException('Respuesta de usuarios inválida.');
    }
    return datos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<void> crear({
    required String nombre,
    required String correo,
    required String telefono,
    required String rol,
    String password = '123456',
  }) async {
    await ApiService.post(ApiRoutes.register, {
      'nombre': nombre,
      'correo': correo,
      'telefono': telefono,
      'password': password,
      'rol': rolParaActualizar(rol),
    });
  }

  static Future<void> actualizar({
    required dynamic id,
    required String nombre,
    required String correo,
    required String telefono,
    required String rol,
  }) async {
    await ApiService.put(ApiRoutes.usuario(id), {
      'nombre': nombre,
      'correo': correo,
      'telefono': telefono,
      'rol': rolParaActualizar(rol),
    });
  }
}
