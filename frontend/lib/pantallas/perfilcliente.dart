import 'package:flutter/material.dart';

import '../components/mensaje_app.dart';
import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'ayuda_pdf.dart';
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
  late Map<String, dynamic> _usuarioActual;
  bool _guardando = false;
  bool _eliminando = false;

  @override
  void initState() {
    super.initState();
    final u = <String, dynamic>{
      ...?widget.usuario,
      ...?SessionService.instancia.usuario,
    };
    _usuarioActual = Map<String, dynamic>.from(u);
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
    final usuario = _usuarioActual;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => Menu(token: token, usuario: usuario),
      ),
    );
  }

  Future<void> _guardar() async {
    final id = _usuarioActual['id'] ?? SessionService.instancia.userId;
    if (id == null) {
      mostrarMensajeApp(context, 'Sesión inválida.');
      return;
    }
    final cambios = {
      'nombre': _nombre.text.trim(),
      'correo': _correo.text.trim(),
      'telefono': _telefono.text.trim(),
    };
    setState(() => _guardando = true);
    try {
      final response = await ApiService.put(
        ApiRoutes.usuario(id),
        cambios,
        token: widget.token,
      );
      final usuarioRespuesta = response['usuario'];
      final datosRespuesta = usuarioRespuesta is Map
          ? Map<String, dynamic>.from(usuarioRespuesta)
          : <String, dynamic>{};
      final usuarioGuardado = {
        ...?SessionService.instancia.usuario,
        ..._usuarioActual,
        ...cambios,
        ...datosRespuesta,
      };
      await SessionService.instancia.updateUsuario(usuarioGuardado);
      if (!mounted) return;
      setState(() {
        _usuarioActual = usuarioGuardado;
        _nombre.text = usuarioGuardado['nombre']?.toString() ?? '';
        _correo.text = usuarioGuardado['correo']?.toString() ?? '';
        _telefono.text = usuarioGuardado['telefono']?.toString() ?? '';
      });
      mostrarMensajeApp(context, 'Perfil actualizado.');
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (_) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo actualizar.');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Widget _campoPerfil({
    required String etiqueta,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 6),
          child: Text(
            etiqueta,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white),
          decoration: AppTheme.redInput(hint: hint),
        ),
      ],
    );
  }

  Future<void> _mostrarAyudaPdf() {
    return Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const AyudaPdf()));
  }

  Future<void> _confirmarEliminarCuenta() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Confirmar eliminación',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          '¿Estás seguro de que deseas eliminar tu cuenta? Esta acción es '
          'permanente.',
          style: TextStyle(color: Colors.white70, height: 1.4),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFF333333),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCELAR'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('ACEPTAR'),
          ),
        ],
      ),
    );
    if (!mounted || confirmar != true) return;

    final id = _usuarioActual['id'] ?? SessionService.instancia.userId;
    if (id == null) {
      mostrarMensajeApp(context, 'Sesión inválida.');
      return;
    }

    setState(() => _eliminando = true);
    try {
      await ApiService.delete(ApiRoutes.usuario(id), token: widget.token);
      await SessionService.instancia.clear();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Iniciosesion()),
        (_) => false,
      );
    } on ApiException catch (e) {
      if (mounted) mostrarMensajeApp(context, e.message);
    } catch (_) {
      if (mounted) mostrarMensajeApp(context, 'No se pudo eliminar la cuenta.');
    } finally {
      if (mounted) setState(() => _eliminando = false);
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
              ScreenHeader(title: 'MI PERFIL', showBack: true, onBack: _volver),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _mostrarAyudaPdf,
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.cardDark,
                    foregroundColor: Colors.white70,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: const Icon(Icons.help_outline, size: 18),
                  label: const Text('Ayuda'),
                ),
              ),
              const SizedBox(height: 25),
              _campoPerfil(
                etiqueta: 'Nombre',
                hint: 'Nombre',
                controller: _nombre,
              ),
              const SizedBox(height: 16),
              _campoPerfil(
                etiqueta: 'Correo electrónico',
                hint: 'Correo',
                controller: _correo,
              ),
              const SizedBox(height: 16),
              _campoPerfil(
                etiqueta: 'Teléfono',
                hint: 'Teléfono',
                controller: _telefono,
                keyboardType: TextInputType.phone,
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
                onPressed: () async {
                  await SessionService.instancia.clear();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const Iniciosesion()),
                    (_) => false,
                  );
                },
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _eliminando ? null : _confirmarEliminarCuenta,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.delete_outline),
                label: const Text(
                  'ELIMINAR CUENTA',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
