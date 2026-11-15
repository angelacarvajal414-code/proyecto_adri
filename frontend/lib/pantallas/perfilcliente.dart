import 'package:flutter/material.dart';

import '../components/mensaje_app.dart';
import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'iniciosesion.dart';
import 'menu.dart';

class Perfilcliente extends StatefulWidget {
  const Perfilcliente({super.key, this.usuario, this.token});
  final Map<String, dynamic>? usuario;
  final String? token;
  @override
  State<Perfilcliente> createState() => _PerfilclienteState();
}

class _PerfilclienteState extends State<Perfilcliente> {
  late final TextEditingController _nombre;
  late final TextEditingController _correo;
  late final TextEditingController _telefono;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final u = widget.usuario ?? SessionService.instancia.usuario ?? {};
    _nombre = TextEditingController(text: u['nombre']?.toString() ?? '');
    _correo = TextEditingController(text: u['correo']?.toString() ?? '');
    _telefono = TextEditingController(text: u['telefono']?.toString() ?? '');
  }

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _telefono.dispose();
    super.dispose();
  }

  void _volver() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
      return;
    }
    // Si no hay pantalla anterior en el stack, ir al menú.
    final token = widget.token ?? SessionService.instancia.token;
    final usuario = widget.usuario ?? SessionService.instancia.usuario;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => Menu(token: token, usuario: usuario),
      ),
    );
  }

  Future<void> _guardar() async {
    final id = widget.usuario?['id'] ?? SessionService.instancia.userId;
    if (id == null) {
      mostrarMensajeApp(context, 'Sesión inválida.');
      return;
    }
    setState(() => _guardando = true);
    try {
      await ApiService.put(ApiRoutes.usuario(id), {
        'nombre': _nombre.text.trim(),
        'correo': _correo.text.trim(),
        'telefono': _telefono.text.trim(),
      });
      SessionService.instancia.updateUsuario({
        ...?SessionService.instancia.usuario,
        'nombre': _nombre.text.trim(),
        'correo': _correo.text.trim(),
        'telefono': _telefono.text.trim(),
      });
      if (!mounted) return;
      mostrarMensajeApp(context, 'Perfil actualizado.');
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (_) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo actualizar.');
    } finally {
      if (mounted) setState(() => _guardando = false);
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
              ScreenHeader(
                title: 'MI PERFIL',
                showBack: true,
                onBack: _volver,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _nombre,
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.redInput(hint: 'Nombre'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _correo,
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.redInput(hint: 'Correo'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _telefono,
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.redInput(hint: 'Teléfono'),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'GUARDAR',
                loading: _guardando,
                onPressed: _guardar,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _volver,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Colors.white24),
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('VOLVER'),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'CERRAR SESIÓN',
                onPressed: () {
                  SessionService.instancia.clear();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const Iniciosesion()),
                    (_) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
