import 'package:flutter/material.dart';

import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'iniciosesion.dart';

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

  Future<void> _guardar() async {
    final id = widget.usuario?['id'] ?? SessionService.instancia.userId;
    if (id == null) return;
    setState(() => _guardando = true);
    try {
      await ApiService.put(
        '/api/usuarios/$id',
        {
          'nombre': _nombre.text.trim(),
          'telefono': _telefono.text.trim(),
        },
        token: widget.token,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar.')),
      );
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
              const ScreenHeader(title: 'MI PERFIL', showBack: true),
              const SizedBox(height: 16),
              AppTheme.logo(height: 90),
              const SizedBox(height: 24),
              TextField(
                controller: _nombre,
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.redInput(hint: 'Nombre'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _correo,
                readOnly: true,
                style: const TextStyle(color: Colors.white70),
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
              PrimaryButton(
                label: 'CERRAR SESIÓN',
                onPressed: () {
                  SessionService.instancia.clear();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const Iniciosesion()),
                    (r) => false,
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
