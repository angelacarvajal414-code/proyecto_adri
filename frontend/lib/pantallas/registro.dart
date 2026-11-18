import 'dart:async';

import 'package:flutter/material.dart';

import '../components/auth_text_field.dart';
import '../components/primary_button.dart';
import '../components/registro_legal_check.dart';
import '../components/registro_password_fields.dart';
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
  bool _aceptaLegal = false;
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

  String? _validar() {
    final nombre = _nombre.text.trim();
    final correo = _correo.text.trim().toLowerCase();
    final p = _contrasena.text;
    if (nombre.isEmpty) return 'Ingresa tu nombre.';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(correo)) {
      return 'Ingresa un correo válido.';
    }
    if (p.length < 6 ||
        !p.contains(RegExp(r'[A-Z]')) ||
        !p.contains(RegExp(r'[0-9]')) ||
        !p.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'La contraseña no cumple los requisitos.';
    }
    if (p != _confirmar.text) return 'Las contraseñas no coinciden.';
    if (!_aceptaLegal) {
      return 'Debes aceptar los Términos y la Política de Privacidad.';
    }
    return null;
  }

  Future<void> _registrar() async {
    final err = _validar();
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final response = await ApiService.post(
        ApiRoutes.register,
        {
          'nombre': _nombre.text.trim(),
          'correo': _correo.text.trim().toLowerCase(),
          'telefono': _telefono.text.trim(),
          'password': _contrasena.text,
        },
        timeout: const Duration(seconds: 90),
      );
      if (!mounted) return;
      final emailEnviado = response['emailEnviado'] == true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Verificarcuenta(
            correo: _correo.text.trim().toLowerCase(),
            emailEnviado: emailEnviado,
            mensajeInicial: response['mensaje']?.toString() ??
                (emailEnviado
                    ? 'Enviamos un código a tu correo.'
                    : 'Cuenta creada; no se pudo enviar el código.'),
          ),
        ),
      );
    } on TimeoutException {
      if (mounted) {
        setState(() => _error = 'Servidor lento. Revisa el código por correo.');
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Sin conexión al servidor.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
              const SizedBox(height: 8),
              AuthTextField(
                controller: _correo,
                hint: 'Correo',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 8),
              AuthTextField(
                controller: _telefono,
                hint: 'Teléfono',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 8),
              RegistroPasswordFields(
                contrasena: _contrasena,
                confirmar: _confirmar,
                ocultarPass: _ocultarPass,
                ocultarConfirm: _ocultarConfirm,
                onTogglePass: () =>
                    setState(() => _ocultarPass = !_ocultarPass),
                onToggleConfirm: () =>
                    setState(() => _ocultarConfirm = !_ocultarConfirm),
              ),
              const SizedBox(height: 14),
              RegistroLegalCheck(
                value: _aceptaLegal,
                onChanged: (v) => setState(() => _aceptaLegal = v ?? false),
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
