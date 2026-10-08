import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'iniciosesion.dart';
import 'recuperarcuenta.dart';

class Perfilcliente extends StatefulWidget {
  const Perfilcliente({super.key, this.usuario, this.token});

  final Map<String, dynamic>? usuario;
  final String? token;

  @override
  State<Perfilcliente> createState() => _PerfilclienteState();
}

class _PerfilclienteState extends State<Perfilcliente> {
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();
  bool _editando = true;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final usuario = widget.usuario ?? {};
    _nombreController.text = (usuario['nombre'] ?? '').toString();
    _correoController.text = (usuario['correo'] ?? '').toString();
    _telefonoController.text = (usuario['telefono'] ?? '').toString();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _guardarCambios() async {
    final nombre = _nombreController.text.trim();
    final correo = _correoController.text.trim();
    if (nombre.isEmpty || !correo.contains('@')) {
      _mostrarMensaje('Ingresa un nombre y un correo válido.');
      return;
    }

    final usuario = widget.usuario ?? {};
    final id = usuario['id'];
    if (widget.token == null || id == null) {
      _mostrarMensaje('Inicia sesión para guardar los cambios del perfil.');
      return;
    }

    setState(() => _guardando = true);
    try {
      await ApiService.put(
        '/api/usuarios/${Uri.encodeComponent(id.toString())}',
        {
          'nombre': nombre,
          'correo': correo,
          'telefono': _telefonoController.text.trim(),
        },
        token: widget.token,
      );
      if (!mounted) return;
      setState(() => _editando = false);
      _mostrarMensaje('Perfil actualizado.');
    } on ApiException catch (error) {
      _mostrarMensaje(error.message);
    } catch (_) {
      _mostrarMensaje('No se pudo conectar con el servidor.');
    } finally {
      if (mounted) setState(() => _guardando = false);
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'PERFIL CLIENTE',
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
              _buildCampo('Nombre', _nombreController, 'Escribe tu nombre'),
              _buildCampo(
                'Correo',
                _correoController,
                'ejemplo@correo.com',
                keyboardType: TextInputType.emailAddress,
              ),
              _buildCampo(
                'Teléfono',
                _telefonoController,
                'Ingresa tu teléfono',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF121212),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Rol · solo lectura',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          'cliente',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Correo verificado',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          'Sí · ✓',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildBoton('EDITAR PERFIL', () {
                setState(() => _editando = true);
              }),
              const SizedBox(height: 12),
              _buildBoton(
                _guardando ? 'GUARDANDO...' : 'GUARDAR CAMBIOS',
                _guardando ? null : _guardarCambios,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RecuperarCuenta(
                      correoInicial: _correoController.text.trim(),
                    ),
                  ),
                ),
                child: const Text(
                  'Cambiar contraseña',
                  style: TextStyle(
                    color: Colors.white,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const Iniciosesion()),
                  (route) => false,
                ),
                child: const Text(
                  'Cerrar sesión',
                  style: TextStyle(
                    color: Colors.white,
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

  Widget _buildCampo(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            enabled: _editando,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: const Color(0xFFB71C1C),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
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

  Widget _buildBoton(String texto, VoidCallback? onPressed) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFB71C1C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          texto,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
