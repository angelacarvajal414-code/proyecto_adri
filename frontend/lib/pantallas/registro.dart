import 'dart:async';

import 'package:flutter/material.dart';

import '../components/auth_text_field.dart';
import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'iniciosesion.dart';
import 'verificarcuenta.dart';

class Registro extends StatefulWidget {
  const Registro({super.key});

  @override
  State<Registro> createState() => _RegistroState();
}

class _RegistroState extends State<Registro> {
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _telefono = TextEditingController();
  final _contrasena = TextEditingController();
  final _confirmar = TextEditingController();
  bool _ocultarPass = true;
  bool _ocultarConfirm = true;
  bool _cargando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _contrasena.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _telefono.dispose();
    _contrasena.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    final nombre = _nombre.text.trim();
    final correo = _correo.text.trim().toLowerCase();
    final password = _contrasena.text;

    if (nombre.isEmpty) {
      setState(() => _error = 'Ingresa tu nombre.');
      return;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo)) {
      setState(() => _error = 'Ingresa un correo válido.');
      return;
    }
    if (password.length < 6 ||
        !password.contains(RegExp(r'[A-Z]')) ||
        !password.contains(RegExp(r'[0-9]')) ||
        !password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      setState(
        () => _error = 'La contraseña no cumple con todos los requisitos.',
      );
      return;
    }
    if (password != _confirmar.text) {
      setState(() => _error = 'Las contraseñas no coinciden.');
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final response = await ApiService.post(ApiRoutes.register, {
        'nombre': nombre,
        'correo': correo,
        'telefono': _telefono.text.trim(),
        'password': password,
      }, timeout: const Duration(seconds: 90));
      if (!mounted) return;
      final emailEnviado = response['emailEnviado'] == true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Verificarcuenta(
            correo: correo,
            emailEnviado: emailEnviado,
            mensajeInicial:
                response['mensaje']?.toString() ??
                (emailEnviado
                    ? 'Enviamos un código de verificación a tu correo.'
                    : 'La cuenta se creó, pero no pudimos enviar el código.'),
          ),
        ),
      );
    } on TimeoutException {
      if (mounted) {
        setState(
          () => _error =
              'El servidor está tardando más de lo esperado. Revisa si recibiste un código por correo antes de volver a registrarte; si no llegó, usa “Reenviar código”.',
        );
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (error) {
      debugPrint('Registration request failed: ${error.runtimeType}');
      if (mounted) {
        setState(
          () => _error =
              'No se pudo conectar con el servidor. Revisa tu conexión e inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Widget _buildRequisito(String texto, bool cumple) {
    return Row(
      children: [
        Icon(
          cumple ? Icons.check_circle : Icons.circle_outlined,
          size: 14,
          color: cumple ? Colors.greenAccent : Colors.green,
        ),
        const SizedBox(width: 6),
        Text(
          texto,
          style: TextStyle(
            color: cumple ? Colors.greenAccent : Colors.green,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _contrasena.text;
    final l6 = p.length >= 6;
    final may = p.contains(RegExp(r'[A-Z]'));
    final num = p.contains(RegExp(r'[0-9]'));
    final sig = p.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'REGISTRO', showBack: true),
              const SizedBox(height: 20),
              AuthTextField(controller: _nombre, hint: 'Nombre'),
              const SizedBox(height: 10),
              AuthTextField(
                controller: _correo,
                hint: 'Correo',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),
              AuthTextField(
                controller: _telefono,
                hint: 'Teléfono',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),
              AuthTextField(
                controller: _contrasena,
                hint: 'Contraseña',
                obscure: _ocultarPass,
                suffix: IconButton(
                  icon: Icon(
                    _ocultarPass ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white70,
                  ),
                  onPressed: () => setState(() => _ocultarPass = !_ocultarPass),
                ),
              ),
              const SizedBox(height: 6),
              // Indicadores de requisitos de contraseña
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRequisito('Mínimo 6 caracteres', l6),
                    const SizedBox(height: 2),
                    _buildRequisito('Al menos una mayúscula', may),
                    const SizedBox(height: 2),
                    _buildRequisito('Al menos un número', num),
                    const SizedBox(height: 2),
                    _buildRequisito(
                      'Al menos un signo especial (!@#\$...)',
                      sig,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              AuthTextField(
                controller: _confirmar,
                hint: 'Confirmar contraseña',
                obscure: _ocultarConfirm,
                suffix: IconButton(
                  icon: Icon(
                    _ocultarConfirm ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white70,
                  ),
                  onPressed: () =>
                      setState(() => _ocultarConfirm = !_ocultarConfirm),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: Colors.redAccent)),
              ],
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'REGISTRARSE',
                loading: _cargando,
                onPressed: _registrar,
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const Iniciosesion()),
                  );
                },
                child: const Text(
                  '¿Ya tienes cuenta? Inicia sesión',
                  style: TextStyle(
                    color: Colors.white70,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
