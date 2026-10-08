import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'nuevacontrasena.dart';

class RecuperarCuenta extends StatefulWidget {
  const RecuperarCuenta({super.key, this.correoInicial = ''});

  final String correoInicial;

  @override
  State<RecuperarCuenta> createState() => _RecuperarCuentaState();
}

class _RecuperarCuentaState extends State<RecuperarCuenta> {
  final _correo = TextEditingController();
  final _codigo = TextEditingController();
  bool _codigoEnviado = false;
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _correo.text = widget.correoInicial;
  }

  @override
  void dispose() {
    _correo.dispose();
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _solicitarCodigo() async {
    final correo = _correo.text.trim();
    if (!correo.contains('@')) {
      _mostrarMensaje('Ingresa un correo válido.');
      return;
    }
    setState(() => _cargando = true);
    try {
      final response = await ApiService.post('/api/recuperar/forgot-password', {
        'correo': correo,
      });
      if (!mounted) return;
      setState(() => _codigoEnviado = true);
      _mostrarMensaje(response['mensaje'] as String? ?? 'Código enviado.');
    } on ApiException catch (error) {
      _mostrarMensaje(error.message);
    } catch (_) {
      _mostrarMensaje('No se pudo conectar con el servidor.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _validar() {
    if (!_codigoEnviado) {
      _solicitarCodigo();
      return;
    }
    if (_correo.text.trim().isEmpty || _codigo.text.trim().isEmpty) {
      _mostrarMensaje('Ingresa el correo y el código.');
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Nuevacontrasena(
          correo: _correo.text.trim(),
          codigo: _codigo.text.trim(),
        ),
      ),
    );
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'RECUPERAR CUENTA',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Image.asset(
                  'assets/imagenes/logo.png',
                  height: 110,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.restaurant, size: 80, color: Colors.red),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Ingresa el código temporal enviado a tu correo para recuperar el acceso.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 24),
              _campo(
                'Correo de recuperación',
                _correo,
                'ejemplo@correo.com',
                TextInputType.emailAddress,
              ),
              if (_codigoEnviado)
                _campo(
                  'Código temporal',
                  _codigo,
                  '1 2 3 4 5 6',
                  TextInputType.number,
                ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB71C1C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: _cargando ? null : _validar,
                  child: Text(
                    _cargando
                        ? 'PROCESANDO...'
                        : _codigoEnviado
                        ? 'CONTINUAR'
                        : 'ENVIAR CÓDIGO',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _cargando ? null : _solicitarCodigo,
                child: const Text(
                  'Reenviar código',
                  style: TextStyle(
                    color: Colors.white,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Volver a iniciar sesión',
                  style: TextStyle(
                    color: Colors.white,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFB71C1C)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text(
                      'VARIANTE · CÓDIGO EXPIRADO',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'El código ha expirado.',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    GestureDetector(
                      onTap: _solicitarCodigo,
                      child: const Text(
                        'Solicitar otro código',
                        style: TextStyle(
                          color: Colors.white,
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _campo(
    String title,
    TextEditingController controller,
    String hint,
    TextInputType type,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: type,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: const Color(0xFFB71C1C),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
