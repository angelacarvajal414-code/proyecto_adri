import 'package:flutter/material.dart';
import '../components/login_form_fields.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/google_login_service.dart';
import '../services/login_service.dart';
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
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _ocultarPassword = true;
  bool _cargando = false;
  String? _errorMensaje;
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  Future<void> _iniciarSesion() async {
    final correo = _emailController.text.trim().toLowerCase();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(correo)) {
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
      await LoginService.loginConCorreo(
        correo: correo,
        password: _passwordController.text,
      );
      if (!mounted) return;
      irHomePorRol(context);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.message.toLowerCase().contains('no ha sido verificada')) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => Verificarcuenta(correo: correo)),
        );
      } else {
        setState(() => _errorMensaje = error.message);
      }
    } catch (error) {
      debugPrint('Error al iniciar sesión: $error');
      if (!mounted) return;
      final msg = error.toString();
      setState(() {
        _errorMensaje = msg.contains('Timeout') || msg.contains('timeout')
            ? 'El servidor tardó demasiado (arranque en frío). Reintenta.'
            : 'No se pudo conectar (${ApiService.baseUrl}).';
      });
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }
  Future<void> _iniciarSesionConGoogle() async {
    if (_cargando) return;
    setState(() {
      _cargando = true;
      _errorMensaje = null;
    });
    try {
      await GoogleLoginService.signIn();
      if (!mounted) return;
      irHomePorRol(context);
    } catch (error) {
      if (GoogleLoginService.isCanceled(error)) return;
      if (mounted) {
        setState(() => _errorMensaje = GoogleLoginService.messageOf(error));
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ScreenHeader(title: 'INICIAR SESIÓN'),
                const SizedBox(height: 20),
                const Text(
                  'Bienvenido a El Rincón de Adri.',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 16),
                LoginFormFields(
                  emailController: _emailController,
                  passwordController: _passwordController,
                  ocultarPassword: _ocultarPassword,
                  onTogglePassword: () =>
                      setState(() => _ocultarPassword = !_ocultarPassword),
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
                        child: const Text(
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
