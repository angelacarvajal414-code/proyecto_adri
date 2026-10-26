import 'package:flutter/foundation.dart';

/// Sesión global: token + usuario autenticado.
class SessionService extends ChangeNotifier {
  SessionService._();
  static final SessionService instancia = SessionService._();

  String? _token;
  Map<String, dynamic>? _usuario;

  String? get token => _token;
  Map<String, dynamic>? get usuario => _usuario;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  /// Roles canónicos del backend: cliente, mesero, cocina, administrador.
  String get rol {
    final r = _usuario?['rol']?.toString().toLowerCase().trim() ?? 'cliente';
    if (r == 'admin') return 'administrador';
    if (r == 'cocinero') return 'cocina';
    return r;
  }

  bool get isAdmin => rol == 'administrador';
  bool get isCocina => rol == 'cocina';
  bool get isMesero => rol == 'mesero';
  bool get isCliente => !isAdmin && !isCocina && !isMesero;

  String get nombre => _usuario?['nombre']?.toString() ?? 'Usuario';
  String get correo => _usuario?['correo']?.toString() ?? '';
  dynamic get userId => _usuario?['id'];

  void setSession({
    required String token,
    required Map<String, dynamic> usuario,
  }) {
    _token = token;
    _usuario = Map<String, dynamic>.from(usuario);
    notifyListeners();
  }

  void updateUsuario(Map<String, dynamic> usuario) {
    _usuario = Map<String, dynamic>.from(usuario);
    notifyListeners();
  }

  void clear() {
    _token = null;
    _usuario = null;
    notifyListeners();
  }
}
