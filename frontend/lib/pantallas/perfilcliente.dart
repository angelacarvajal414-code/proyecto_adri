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
  late Map<String, dynamic> _usuarioActual;
  bool _guardando = false;
  bool _eliminando = false;

  @override
  void initState() {
    super.initState();
    final u = widget.usuario ?? SessionService.instancia.usuario ?? {};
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
      SessionService.instancia.updateUsuario(usuarioGuardado);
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
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.cardDark,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: SizedBox(
          width: 420,
          height: 520,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.picture_as_pdf_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Ayuda - Mi perfil.pdf',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar',
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),
                const Divider(color: Colors.white24),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    color: const Color(0xFFF4F4F4),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'MI PERFIL',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Desde esta pantalla puedes consultar y actualizar '
                            'tu nombre, correo electrónico y teléfono.',
                            style: TextStyle(
                              color: Colors.black87,
                              height: 1.5,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Guardar cambios',
                            style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Edita los campos que necesites y pulsa GUARDAR '
                            'para actualizar tu información.',
                            style: TextStyle(
                              color: Colors.black87,
                              height: 1.5,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Cerrar sesión',
                            style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Usa CERRAR SESIÓN para salir de tu cuenta en este '
                            'dispositivo.',
                            style: TextStyle(
                              color: Colors.black87,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text('1 de 1', style: TextStyle(color: Colors.white54)),
              ],
            ),
          ),
        ),
      ),
    );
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
              const SizedBox(height: 24),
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
              OutlinedButton(
                onPressed: _volver,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Colors.white24),
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('VOLVER'),
              ),
              const SizedBox(height: 18),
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
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: const Icon(Icons.help_outline, size: 18),
                  label: const Text('Ayuda (PDF)'),
                ),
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
