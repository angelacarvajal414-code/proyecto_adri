import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'session_service.dart';

/// Cliente HTTP alineado con el backend de proyecto_adri (Express + Supabase).
///
/// Base URL:
/// - Android emulador: http://10.0.2.2:3000
/// - iOS simulador / desktop / web: http://localhost:3000
/// - Dispositivo físico: cambia [overrideBaseUrl] a la IP de tu PC (ej. http://192.168.1.10:3000)
class ApiService {
  /// Cambia esto si pruebas en dispositivo físico o servidor remoto.
  static String? overrideBaseUrl;

  static String get baseUrl {
    if (overrideBaseUrl != null && overrideBaseUrl!.isNotEmpty) {
      return overrideBaseUrl!;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  static String? get _token => SessionService.instancia.token;

  static Map<String, String> _headers({String? token, bool json = true}) {
    final t = token ?? _token;
    return {
      if (json) 'Content-Type': 'application/json',
      if (t != null && t.isNotEmpty) 'Authorization': 'Bearer $t',
    };
  }

  static Future<Map<String, dynamic>> get(
    String path, {
    String? token,
    Map<String, String>? query,
  }) async {
    var uri = Uri.parse('$baseUrl$path');
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(queryParameters: query);
    }
    final response = await http
        .get(uri, headers: _headers(token: token))
        .timeout(const Duration(seconds: 15));
    return _decode(response);
  }

  static Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl$path'),
          headers: _headers(token: token),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));
    return _decode(response);
  }

  static Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl$path'),
          headers: _headers(token: token),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));
    return _decode(response);
  }

  static Future<Map<String, dynamic>> delete(
    String path, {
    String? token,
  }) async {
    final response = await http
        .delete(Uri.parse('$baseUrl$path'), headers: _headers(token: token))
        .timeout(const Duration(seconds: 15));
    return _decode(response);
  }

  /// Health check del backend.
  static Future<bool> ping() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  static Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> decoded;
    try {
      decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      decoded = {
        'error': 'Respuesta inválida del servidor (${response.statusCode})',
      };
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final msg =
          decoded['error']?.toString() ??
          decoded['mensaje']?.toString() ??
          'Error del servidor (${response.statusCode})';
      throw ApiException(msg, statusCode: response.statusCode);
    }
    return decoded;
  }
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Endpoints documentados del backend (referencia rápida).
abstract class ApiRoutes {
  // Auth
  static const register = '/api/auth/register';
  static const login = '/api/auth/login';
  static const verificarCuenta = '/api/auth/verificar-cuenta';
  static const reenviarCodigoVerificacion = '/api/auth/reenviar-codigo';
  static const perfil = '/api/auth/perfil';
  static const google = '/api/auth/google';

  // Recuperar
  static const forgotPassword = '/api/recuperar/forgot-password';
  static const verifyCode = '/api/recuperar/verify-code';

  // Usuarios
  static const usuarios = '/api/usuarios/';
  static String usuario(id) => '/api/usuarios/$id';

  // Productos
  static const productos = '/api/productos/';
  static const productosDisponibles = '/api/productos/disponibles';
  static String producto(id) => '/api/productos/$id';
  static String productoStock(id) => '/api/productos/$id/stock';
  static String productoDisponibilidad(id) =>
      '/api/productos/$id/disponibilidad';

  // Menú
  static const menu = '/api/menu/';
  static const menuDisponibles = '/api/menu/disponibles';
  static String menuItem(id) => '/api/menu/$id';

  // Pedidos
  static const pedidos = '/api/pedidos/';
  static const misPedidos = '/api/pedidos/mis-pedidos';
  static String pedido(id) => '/api/pedidos/$id';
  static String pedidoEstado(id) => '/api/pedidos/$id/estado';

  // Reseñas
  static const resenas = '/api/resenas/';
  static const misResenas = '/api/resenas/mis-resenas';
  static String resena(id) => '/api/resenas/$id';
  static String resenasProducto(id) => '/api/resenas/producto/$id';

  // Mesas
  static const mesas = '/api/mesas/';
  static String mesa(id) => '/api/mesas/$id';

  // Categorías
  static const categorias = '/api/categorias/';
  static String categoria(id) => '/api/categorias/$id';

  // Adicionales
  static const adicionales = '/api/adicionales/';
  static String adicional(id) => '/api/adicionales/$id';

  // Chat
  static const chat = '/api/chat/';
  static String chatHistorial(sesionId) => '/api/chat/historial/$sesionId';
}
