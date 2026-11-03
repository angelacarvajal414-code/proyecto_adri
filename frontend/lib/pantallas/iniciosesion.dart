import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../services/nav_helper.dart';
import '../theme/app_theme.dart';
import 'recuperarcuenta.dart';
import 'registro.dart';
import 'verificarcuenta.dart';

class Iniciosesion extends StatefulWidget {
  const Iniciosesion({super.key});

  @override
  State<Iniciosesion> createState() => _IniciosesionState();
}

class _IniciosesionState extends State<Iniciosesion> {
  static const _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '929559927183-d8qndb2b0ejqdu3hl5c013rq7906mkj7.apps.googleusercontent.com',
  );
  static const _googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue:
        '929559927183-d8qndb2b0ejqdu3hl5c013rq7906mkj7.apps.googleusercontent.com',
  );
  static const _googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );
  static final _googleSignIn = GoogleSignIn.instance;
  static Future<void>? _googleInitialization;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _ocultarPassword = true;
  bool _cargando = false;
  String? _errorMensaje;

  Future<void> _inicializarGoogleSignIn() {
    final initialization = _googleInitialization;
    if (initialization != null) return initialization;

    final Future<void> nextInitialization;
    if (kIsWeb) {
      if (_googleWebClientId.isEmpty) {
        throw StateError(
          'Falta configurar GOOGLE_WEB_CLIENT_ID para iniciar sesión con Google en web.',
        );
      }
      nextInitialization = _googleSignIn.initialize(
        clientId: _googleWebClientId,
      );
    } else {
      if (_googleServerClientId.isEmpty) {
        throw StateError(
          'Falta configurar GOOGLE_SERVER_CLIENT_ID para validar el token en el backend.',
        );
      }

      final clientId = switch (defaultTargetPlatform) {
        TargetPlatform.iOS || TargetPlatform.macOS => _googleIosClientId,
        TargetPlatform.android => null,
        _ => throw StateError(
          'El inicio con Google no está configurado para esta plataforma.',
        ),
      };

      if (defaultTargetPlatform != TargetPlatform.android &&
          (clientId == null || clientId.isEmpty)) {
        throw StateError(
          'Falta configurar GOOGLE_IOS_CLIENT_ID para esta plataforma.',
        );
      }

      nextInitialization = _googleSignIn.initialize(
        clientId: clientId,
        serverClientId: _googleServerClientId,
      );
    }

    _googleInitialization = nextInitialization;
    return nextInitialization;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesionConGoogle() async {
    if (_cargando) return;

    setState(() {
      _cargando = true;
      _errorMensaje = null;
    });

    try {
      await _inicializarGoogleSignIn();
      if (!_googleSignIn.supportsAuthenticate()) {
        throw StateError(
          'Esta plataforma no permite iniciar sesión con el selector de Google.',
        );
      }

      final googleUser = await _googleSignIn.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw StateError(
          'Google no devolvió un ID token. Revisa los client IDs de OAuth.',
        );
      }

      final response = await ApiService.post(ApiRoutes.google, {
        'idToken': idToken,
      });
      if (!mounted) return;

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
      irHomePorRol(context);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return;
      if (mounted) {
        setState(() {
          _errorMensaje =
              error.description ?? 'No se pudo autenticar la cuenta de Google.';
        });
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _errorMensaje = error.message);
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMensaje = error is StateError
              ? error.message
              : 'No se pudo iniciar sesión con Google. $error';
        });
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _iniciarSesion() async {
    final correo = _emailController.text.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo)) {
      setState(() => _errorMensaje = 'Ingresa un correo válido.');
      return;
    }
    if (_passwordController.text.isEmpty) {
      setState(() => _errorMensaje = 'Ingresa tu contraseña.');
      return;
    }
    setState(() {
      _cargando = true;
      _errorMensaje = null;
    });
    try {
      final response = await ApiService.post(ApiRoutes.login, {
        'correo': correo,
        'password': _passwordController.text,
      });
      if (!mounted) return;
      final token = response['token'];
      final usuarioResponse = response['usuario'];
      if (token is! String || usuarioResponse is! Map) {
        throw const ApiException(
          'El servidor devolvió una respuesta de inicio de sesión inválida.',
        );
      }
      final usuario = Map<String, dynamic>.from(usuarioResponse);
      SessionService.instancia.setSession(token: token, usuario: usuario);
      irHomePorRol(context);
    } on ApiException catch (error) {
      if (mounted) {
        if (error.message.toLowerCase().contains('no ha sido verificada')) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Verificarcuenta(
                correo: _emailController.text.trim().toLowerCase(),
              ),
            ),
          );
        } else {
          setState(() => _errorMensaje = error.message);
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _errorMensaje = 'No se pudo conectar con el servidor.');
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ScreenHeader(title: 'INICIAR SESIÓN'),
                const SizedBox(height: 20),
                const Text(
                  'Bienvenido a El Rincón de Adri.',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Correo',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.emailAddress,
                  decoration: AppTheme.redInput(hint: 'ana.perez@correo.com'),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Contraseña',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _passwordController,
                  obscureText: _ocultarPassword,
                  style: const TextStyle(color: Colors.white),
                  decoration: AppTheme.redInput(
                    hint: '••••••••',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _ocultarPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.white,
                      ),
                      onPressed: () =>
                          setState(() => _ocultarPassword = !_ocultarPassword),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RecuperarCuenta(
                          correoInicial: _emailController.text.trim(),
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'Olvidé mi contraseña',
                    style: TextStyle(
                      color: Colors.white,
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ElevatedButton(
                  onPressed: _cargando ? null : _iniciarSesion,
                  style: AppTheme.primaryButtonStyle(height: 54),
                  child: Text(_cargando ? 'INGRESANDO...' : 'INICIAR SESIÓN'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: _cargando ? null : _iniciarSesionConGoogle,
                        child: _cargando
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Iniciar con Google',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  decoration: TextDecoration.underline,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextButton(
                        onPressed: _cargando
                            ? null
                            : () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const Registro(),
                                ),
                              ),
                        child: const Text(
                          'Crear cuenta',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            decoration: TextDecoration.underline,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_errorMensaje != null) ...[
                  const SizedBox(height: 16),
                  AppTheme.errorBox(
                    title: 'ACCESO INVÁLIDO',
                    message: _errorMensaje!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
