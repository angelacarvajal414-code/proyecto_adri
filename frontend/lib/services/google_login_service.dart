import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'api_service.dart';
import 'session_service.dart';

class GoogleLoginService {
  /// Debe ser el Client ID tipo **Web** de Google Cloud Console.
  /// El mismo valor debe estar en Render como GOOGLE_CLIENT_ID.
  static const _googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue:
        '929559927183-d8qndb2b0ejqdu3hl5c013rq7906mkj7.apps.googleusercontent.com',
  );
  static const _googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );
  static final _googleSignIn = GoogleSignIn.instance;
  static Future<void>? _init;

  static Future<void> _ensureInit() {
    if (_init != null) return _init!;
    if (kIsWeb) {
      if (_googleWebClientId.isEmpty) {
        throw StateError('Falta GOOGLE_WEB_CLIENT_ID para Google en web.');
      }
      _init = _googleSignIn.initialize(clientId: _googleWebClientId);
      return _init!;
    }
    if (_googleWebClientId.isEmpty) {
      throw StateError(
        'Falta el Web Client ID (serverClientId). Sin él Android no entrega idToken.',
      );
    }
    final clientId = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => _googleIosClientId,
      TargetPlatform.android => null,
      _ => throw StateError('Google no configurado en esta plataforma.'),
    };
    if (defaultTargetPlatform != TargetPlatform.android &&
        (clientId == null || clientId.isEmpty)) {
      throw StateError('Falta GOOGLE_IOS_CLIENT_ID.');
    }
    // serverClientId = Web Client ID → genera idToken verificable en backend.
    _init = _googleSignIn.initialize(
      clientId: clientId,
      serverClientId: _googleWebClientId,
    );
    return _init!;
  }

  /// Autentica con Google y guarda sesión.
  static Future<void> signIn() async {
    await _ensureInit();
    if (!_googleSignIn.supportsAuthenticate()) {
      throw StateError('Esta plataforma no permite Google Sign-In.');
    }

    final googleUser = await _googleSignIn.authenticate();
    final idToken = googleUser.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError(
        'Google no devolvió idToken. En Android: registra el SHA-1 del keystore '
        'en Google Cloud (OAuth Android) y usa el Client ID tipo Web como '
        'serverClientId. En web: revisa el Client ID y orígenes autorizados.',
      );
    }

    debugPrint('Google idToken OK, enviando a ${ApiService.baseUrl}${ApiRoutes.google}');
    final response = await ApiService.post(
      ApiRoutes.google,
      {'idToken': idToken},
      timeout: ApiService.loginTimeout,
    );
    final token = response['token'];
    final usuarioResponse = response['usuario'];
    if (token is! String || token.isEmpty || usuarioResponse is! Map) {
      throw const ApiException('Respuesta de Google inválida del servidor.');
    }
    await SessionService.instancia.setSession(
      token: token,
      usuario: Map<String, dynamic>.from(usuarioResponse),
    );
  }

  static bool isCanceled(Object error) =>
      error is GoogleSignInException &&
      error.code == GoogleSignInExceptionCode.canceled;

  static String messageOf(Object error) {
    if (error is GoogleSignInException) {
      return error.description ?? 'No se pudo autenticar con Google.';
    }
    if (error is StateError) return error.message;
    if (error is ApiException) return error.message;
    return 'No se pudo iniciar sesión con Google. $error';
  }
}
