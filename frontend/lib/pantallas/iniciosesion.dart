import 'package:flutter/material.dart';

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
                AppTheme.screenTitle('INICIAR SESIÓN'),
                const SizedBox(height: 16),
                Center(child: AppTheme.logo(height: 110)),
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
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const Registro()),
                  ),
                  child: const Text(
                    'Crear cuenta',
                    style: TextStyle(
                      color: Colors.white,
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (_errorMensaje != null) ...[
                  const SizedBox(height: 16),
                  AppTheme.errorBox(
                    title: 'VARIANTE · ACCESO INVÁLIDO',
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
