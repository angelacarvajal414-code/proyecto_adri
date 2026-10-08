import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'iniciosesion.dart';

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
  final _codigo = TextEditingController();
  bool _esperandoCodigo = false;
  bool _cargando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _telefono.dispose();
    _contrasena.dispose();
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (_nombre.text.trim().isEmpty ||
        _correo.text.trim().isEmpty ||
        _contrasena.text.isEmpty) {
      _mostrarMensaje('Completa nombre, correo y contraseña.');
      return;
    }
    setState(() => _cargando = true);
    try {
      final response = await ApiService.post('/api/auth/register', {
        'nombre': _nombre.text.trim(),
        'correo': _correo.text.trim(),
        'telefono': _telefono.text.trim(),
        'password': _contrasena.text,
      });
      if (!mounted) return;
      setState(() => _esperandoCodigo = true);
      _mostrarMensaje(
        response['mensaje'] as String? ??
            'Ingresa el código enviado a tu correo.',
      );
    } on ApiException catch (error) {
      _mostrarMensaje(error.message);
    } catch (_) {
      _mostrarMensaje('No se pudo conectar con el servidor.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _verificarCuenta() async {
    if (_codigo.text.trim().isEmpty) {
      _mostrarMensaje('Ingresa el código enviado a tu correo.');
      return;
    }
    setState(() => _cargando = true);
    try {
      await ApiService.post('/api/auth/verificar-cuenta', {
        'correo': _correo.text.trim(),
        'codigo': _codigo.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cuenta verificada. Inicia sesión.')),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Iniciosesion()),
        (route) => false,
      );
    } on ApiException catch (error) {
      _mostrarMensaje(error.message);
    } catch (_) {
      _mostrarMensaje('No se pudo conectar con el servidor.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _mostrarMensaje(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('CREAR CUENTA'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          children: [
            if (!_esperandoCodigo) ...[
              _campo('Nombre', _nombre),
              _campo('Correo', _correo, tipo: TextInputType.emailAddress),
              _campo('Teléfono', _telefono, tipo: TextInputType.phone),
              _campo('Contraseña', _contrasena, oculto: true),
            ] else ...[
              Text(
                'Escribe el código enviado a ${_correo.text.trim()}.',
                style: const TextStyle(color: Colors.white70),
              ),
              _campo(
                'Código de verificación',
                _codigo,
                tipo: TextInputType.number,
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _cargando
                    ? null
                    : _esperandoCodigo
                    ? _verificarCuenta
                    : _registrar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB71C1C),
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  _cargando
                      ? 'PROCESANDO...'
                      : _esperandoCodigo
                      ? 'VERIFICAR CUENTA'
                      : 'REGISTRARME',
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Volver a iniciar sesión'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campo(
    String etiqueta,
    TextEditingController controller, {
    TextInputType tipo = TextInputType.text,
    bool oculto = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: tipo,
        obscureText: oculto,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: etiqueta,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: const Color(0xFFB81418),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
