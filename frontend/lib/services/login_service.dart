import 'dart:async';

import 'package:flutter/foundation.dart';

import 'api_service.dart';
import 'session_service.dart';

class LoginService {
  /// Login con correo/contraseña. Despierta Render si hace falta.
  static Future<void> loginConCorreo({
    required String correo,
    required String password,
  }) async {
    debugPrint('Login → ${ApiService.baseUrl}${ApiRoutes.login}');
    // Cold start de Render: despertar antes del POST.
    await ApiService.wakeUp();
    try {
      final response = await ApiService.post(
        ApiRoutes.login,
        {
          'correo': correo.trim().toLowerCase(),
          'password': password,
        },
        timeout: ApiService.loginTimeout,
      );
      final token = response['token'];
      final usuarioResponse = response['usuario'];
      if (token is! String || token.isEmpty || usuarioResponse is! Map) {
        throw const ApiException(
          'El servidor devolvió una respuesta de inicio de sesión inválida.',
        );
      }
      SessionService.instancia.setSession(
        token: token,
        usuario: Map<String, dynamic>.from(usuarioResponse),
      );
    } on TimeoutException {
      throw const ApiException(
        'El servidor tardó demasiado en responder (posible arranque en frío). '
        'Espera unos segundos e inténtalo de nuevo.',
      );
    }
  }
}
