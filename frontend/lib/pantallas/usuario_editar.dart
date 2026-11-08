import 'package:flutter/material.dart';

import '../components/mensaje_app.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/usuario_admin_service.dart';
import '../theme/app_theme.dart';

class UsuarioEditar extends StatefulWidget {
  const UsuarioEditar({super.key, this.usuario, this.token});
  final Map<String, dynamic>? usuario;
  final String? token;
  @override
  State<UsuarioEditar> createState() => _UsuarioEditarState();
}

class _UsuarioEditarState extends State<UsuarioEditar> {
  late final TextEditingController _nombre;
  late final TextEditingController _correo;
  late final TextEditingController _telefono;
  late String _rol;
  bool _eraAdmin = false;
  bool _guardando = false;
  bool get _esNuevo => widget.usuario == null;

  @override
  void initState() {
    super.initState();
    final u = widget.usuario ?? {};
    _nombre = TextEditingController(text: u['nombre']?.toString() ?? '');
    _correo = TextEditingController(text: u['correo']?.toString() ?? '');
    _telefono = TextEditingController(text: u['telefono']?.toString() ?? '');
    final actual = UsuarioAdminService.normalizarRol(u['rol']?.toString());
    _eraAdmin = actual == 'administrador';
    // Dropdown solo con roles asignables (sin admin)
    _rol = UsuarioAdminService.rolesAsignables.contains(actual)
        ? actual
        : 'cliente';
  }

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _telefono.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_nombre.text.trim().isEmpty || _correo.text.trim().isEmpty) {
      mostrarMensajeApp(context, 'Nombre y correo son obligatorios.');
      return;
    }
    setState(() => _guardando = true);
    try {
      if (_esNuevo) {
        await UsuarioAdminService.crear(
          nombre: _nombre.text.trim(),
          correo: _correo.text.trim(),
          telefono: _telefono.text.trim(),
          rol: _rol,
        );
      } else {
        await UsuarioAdminService.actualizar(
          id: widget.usuario!['id'],
          nombre: _nombre.text.trim(),
          correo: _correo.text.trim(),
          telefono: _telefono.text.trim(),
          rol: _rol,
        );
      }
      if (!mounted) return;
      mostrarMensajeApp(context, 'Usuario guardado.');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (e) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo guardar: $e');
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
                title: _esNuevo ? 'NUEVO USUARIO' : 'EDITAR USUARIO',
                showBack: true,
              ),
              const SizedBox(height: 16),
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
              const SizedBox(height: 12),
              const Text(
                'Rol',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              if (_eraAdmin)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Este usuario era administrador. Al guardar se asignará '
                    'el rol elegido (cliente, mesero o cocina).',
                    style: TextStyle(color: Colors.orangeAccent, fontSize: 12),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _rol,
                    isExpanded: true,
                    dropdownColor: AppColors.primaryDark,
                    style: const TextStyle(color: Colors.white),
                    items: UsuarioAdminService.rolesAsignables
                        .map(
                          (r) => DropdownMenuItem(
                            value: r,
                            child: Text(r.toUpperCase()),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _rol = v);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _guardando ? null : _guardar,
                style: AppTheme.primaryButtonStyle(height: 54),
                child: Text(_guardando ? 'GUARDANDO...' : 'GUARDAR'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
