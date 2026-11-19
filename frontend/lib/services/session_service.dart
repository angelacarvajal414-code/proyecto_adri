import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sesión global guardada localmente hasta que expire el JWT.
class SessionService extends ChangeNotifier {
  SessionService._();
  static final SessionService instancia = SessionService._();

  static const _kToken = 'session_token';
  static const _kUsuario = 'session_usuario';
  String? _token;
  Map<String, dynamic>? _usuario;

  String? get token => _token;
  Map<String, dynamic>? get usuario => _usuario;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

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

  Future<void> setSession({
    required String token,
    required Map<String, dynamic> usuario,
  }) async {
    _token = token;
    _usuario = Map<String, dynamic>.from(usuario);
    notifyListeners();
    await _persistir();
  }

  Future<void> updateUsuario(Map<String, dynamic> usuario) async {
    _usuario = Map<String, dynamic>.from(usuario);
    notifyListeners();
    await _persistir();
  }

  Future<void> clear() async {
    _token = null;
    _usuario = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kUsuario);
    await prefs.remove('session_saved_at_ms');
  }

  /// Restaura la sesión si el JWT todavía no ha expirado.
  Future<bool> restaurar() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_kToken);
    final usuarioRaw = prefs.getString(_kUsuario);

    if (token == null || token.isEmpty || usuarioRaw == null) {
      await clear();
      return false;
    }

    final expiracion = _jwtExpMs(token);
    if (expiracion == null ||
        DateTime.now().millisecondsSinceEpoch >= expiracion) {
      await clear();
      return false;
    }

    try {
      final usuario = jsonDecode(usuarioRaw);
      if (usuario is! Map || usuario['id'] == null) {
        await clear();
        return false;
      }
      _token = token;
      _usuario = Map<String, dynamic>.from(usuario);
      notifyListeners();
      return true;
    } catch (_) {
      await clear();
      return false;
    }
  }

  /// Lee claim `exp` del JWT (segundos → ms). Sin dependencia extra.
  int? _jwtExpMs(String token) {
    try {
      final parts = token.split('.');
      if (parts.length < 2) return null;
      var payload = parts[1].replaceAll('-', '+').replaceAll('_', '/');
      final mod = payload.length % 4;
      if (mod > 0) payload += '=' * (4 - mod);
      final map = jsonDecode(utf8.decode(base64.decode(payload)));
      if (map is! Map) return null;
      final exp = map['exp'];
      if (exp is int) return exp * 1000;
      if (exp is num) return exp.toInt() * 1000;
    } catch (_) {}
    return null;
  }

  Future<void> _persistir() async {
    if (_token == null || _usuario == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, _token!);
    await prefs.setString(_kUsuario, jsonEncode(_usuario));
  }
}
