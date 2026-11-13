import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sesión global con caché local.
/// Válida hasta 15 minutos desde el login o hasta que expire el JWT
/// (lo que ocurra primero).
class SessionService extends ChangeNotifier {
  SessionService._();
  static final SessionService instancia = SessionService._();

  static const _kToken = 'session_token';
  static const _kUsuario = 'session_usuario';
  static const _kSavedAt = 'session_saved_at_ms';
  static const Duration maxDuracion = Duration(minutes: 15);

  String? _token;
  Map<String, dynamic>? _usuario;
  DateTime? _savedAt;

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
    _savedAt = DateTime.now();
    notifyListeners();
    await _persistir();
  }

  void updateUsuario(Map<String, dynamic> usuario) {
    _usuario = Map<String, dynamic>.from(usuario);
    notifyListeners();
    _persistir();
  }

  Future<void> clear() async {
    _token = null;
    _usuario = null;
    _savedAt = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kUsuario);
    await prefs.remove(_kSavedAt);
  }

  /// Restaura sesión desde caché si sigue vigente.
  /// Retorna true si hay sesión válida.
  Future<bool> restaurar() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_kToken);
    final usuarioRaw = prefs.getString(_kUsuario);
    final savedMs = prefs.getInt(_kSavedAt);

    if (token == null ||
        token.isEmpty ||
        usuarioRaw == null ||
        savedMs == null) {
      await clear();
      return false;
    }

    if (!_sigueVigente(token: token, savedAtMs: savedMs)) {
      await clear();
      return false;
    }

    try {
      final usuario = jsonDecode(usuarioRaw);
      if (usuario is! Map) {
        await clear();
        return false;
      }
      _token = token;
      _usuario = Map<String, dynamic>.from(usuario);
      _savedAt = DateTime.fromMillisecondsSinceEpoch(savedMs);
      notifyListeners();
      return true;
    } catch (_) {
      await clear();
      return false;
    }
  }

  bool _sigueVigente({required String token, required int savedAtMs}) {
    final now = DateTime.now();
    final savedAt = DateTime.fromMillisecondsSinceEpoch(savedAtMs);
    final limiteCache = savedAt.add(maxDuracion);
    if (now.isAfter(limiteCache)) return false;

    final expMs = _jwtExpMs(token);
    if (expMs != null && now.millisecondsSinceEpoch >= expMs) {
      return false;
    }
    return true;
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
    if (_token == null || _usuario == null || _savedAt == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, _token!);
    await prefs.setString(_kUsuario, jsonEncode(_usuario));
    await prefs.setInt(_kSavedAt, _savedAt!.millisecondsSinceEpoch);
  }
}
