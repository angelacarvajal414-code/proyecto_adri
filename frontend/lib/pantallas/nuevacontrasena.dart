import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'iniciosesion.dart';

class Nuevacontrasena extends StatefulWidget {
  const Nuevacontrasena({super.key, this.correo = '', this.codigo = ''});

  final String correo;
  final String codigo;

  @override
  State<Nuevacontrasena> createState() => _NuevacontrasenaState();
}

class _NuevacontrasenaState extends State<Nuevacontrasena> {
  final _pass1Controller = TextEditingController();
  final _pass2Controller = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;
  String? _errorText;
  bool _exito = false;
  bool _cargando = false;

  Future<void> _guardarContrasena() async {
    FocusScope.of(context).unfocus();
    final p1 = _pass1Controller.text.trim();
    final p2 = _pass2Controller.text.trim();

    if (p1.isEmpty || p2.isEmpty) {
      setState(() {
        _errorText = 'Por favor ingresa y confirma la contraseña.';
        _exito = false;
      });
      return;
    }

    if (p1 != p2) {
      setState(() {
        _errorText = 'Las contraseñas no coinciden. Revisa la confirmación.';
        _exito = false;
      });
      return;
    }

    if (p1.length < 6) {
      setState(() {
        _errorText = 'La contraseña debe tener al menos 6 caracteres.';
        _exito = false;
      });
      return;
    }

    setState(() => _cargando = true);
    try {
      await ApiService.post('/api/recuperar/verify-code', {
        'correo': widget.correo,
        'codigo': widget.codigo,
        'nuevaContrasena': p1,
      });
      if (!mounted) return;
      setState(() {
        _errorText = null;
        _exito = true;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorText = error.message;
        _exito = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorText = 'No se pudo conectar con el servidor.';
        _exito = false;
      });
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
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
                'NUEVA CONTRASEÑA',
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
                  height: 100,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.restaurant, size: 80, color: Colors.red),
                ),
              ),
              const SizedBox(height: 20),
              _campoPass(
                'Nueva contraseña',
                _pass1Controller,
                _obscure1,
                () => setState(() => _obscure1 = !_obscure1),
              ),
              _campoPass(
                'Confirmar contraseña',
                _pass2Controller,
                _obscure2,
                () => setState(() => _obscure2 = !_obscure2),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB71C1C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: _cargando ? null : _guardarContrasena,
                  child: Text(
                    _cargando ? 'GUARDANDO...' : 'GUARDAR CONTRASEÑA',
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
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Volver al acceso',
                  style: TextStyle(
                    color: Colors.white,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 16),
                _cajaEstado(
                  titulo: 'VARIANTE · NO COINCIDEN',
                  mensaje: _errorText!,
                ),
              ],
              if (_exito) ...[
                const SizedBox(height: 16),
                _cajaEstado(
                  titulo: 'VARIANTE · ACTUALIZACIÓN CORRECTA',
                  mensaje: 'Tu contraseña fue actualizada.',
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB71C1C),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () => Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const Iniciosesion(),
                          ),
                          (route) => false,
                        ),
                        child: const Text(
                          'IR AL ACCESO',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _campoPass(
    String title,
    TextEditingController controller,
    bool obscure,
    VoidCallback toggle,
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
            obscureText: obscure,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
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
              suffixIcon: IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.white,
                ),
                onPressed: toggle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cajaEstado({
    required String titulo,
    required String mensaje,
    Widget? child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFB71C1C)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            mensaje,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          ?child,
        ],
      ),
    );
  }
}
