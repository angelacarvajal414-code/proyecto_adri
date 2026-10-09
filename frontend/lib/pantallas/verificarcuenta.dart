import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/api_service.dart';
import 'iniciosesion.dart';

class Verificarcuenta extends StatefulWidget {
  const Verificarcuenta({super.key, this.correo = ''});

  final String correo;

  @override
  State<Verificarcuenta> createState() => _VerificarcuentaState();
}

class _VerificarcuentaState extends State<Verificarcuenta> {
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _codigoController = TextEditingController();
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _correoController.text = widget.correo;
  }

  @override
  void dispose() {
    _correoController.dispose();
    _codigoController.dispose();
    super.dispose();
  }

  String? get _correoValido {
    final correo = _correoController.text.trim();
    if (correo.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo)) {
      return 'Ingresa un correo válido.';
    }
    return null;
  }

  Future<void> _verificarCuenta() async {
    final errorCorreo = _correoValido;
    if (errorCorreo != null) {
      _mostrarMensaje(errorCorreo);
      return;
    }

    final codigo = _codigoController.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(codigo)) {
      _mostrarMensaje('Ingresa el código de 6 dígitos enviado a tu correo.');
      return;
    }

    setState(() => _cargando = true);
    try {
      final response = await ApiService.post('/api/auth/verificar-cuenta', {
        'correo': _correoController.text.trim(),
        'codigo': codigo,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['mensaje'] as String? ?? 'Cuenta verificada.'),
        ),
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

  Future<void> _reenviarCodigo() async {
    final errorCorreo = _correoValido;
    if (errorCorreo != null) {
      _mostrarMensaje(errorCorreo);
      return;
    }

    setState(() => _cargando = true);
    try {
      final response = await ApiService.post('/api/auth/reenviar-codigo', {
        'correo': _correoController.text.trim(),
      });
      _mostrarMensaje(
        response['mensaje'] as String? ?? 'Código enviado a tu correo.',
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
    const redColor = Color(0xFFC81D1D);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              const Text(
                'VERIFICACIÓN',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  fontFamily: 'serif',
                ),
              ),
              const SizedBox(height: 25),
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: redColor, width: 2),
                ),
                child: const Icon(
                  Icons.mark_email_read_outlined,
                  color: redColor,
                  size: 45,
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'Ingresa el código de verificación enviado a tu correo para activar tu cuenta.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _correoController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Correo de la cuenta',
                  labelStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: const Color(0xFF121212),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: redColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: redColor, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Código de verificación',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _codigoController,
                obscureText: true,
                obscuringCharacter: '•',
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  letterSpacing: 6,
                ),
                decoration: InputDecoration(
                  hintText: '••••••',
                  hintStyle: const TextStyle(
                    color: Colors.white60,
                    letterSpacing: 6,
                  ),
                  counterText: '',
                  fillColor: const Color(0xFF121212),
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: redColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: redColor, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _btn(
                _cargando ? 'VERIFICANDO...' : 'VERIFICAR CUENTA',
                _cargando ? null : _verificarCuenta,
              ),
              const SizedBox(height: 10),
              _btn(
                _cargando ? 'PROCESANDO...' : 'REENVIAR CÓDIGO',
                _cargando ? null : _reenviarCodigo,
              ),
              const SizedBox(height: 10),
              _btn(
                'VOLVER AL ACCESO',
                _cargando ? null : () => Navigator.pop(context),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF121212),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: redColor),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.pending_outlined, color: redColor, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tu cuenta está pendiente de verificación.',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                '¡Gracias por confiar en nosotros!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _btn(String text, VoidCallback? onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC81D1D),
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
      ),
    );
  }
}
