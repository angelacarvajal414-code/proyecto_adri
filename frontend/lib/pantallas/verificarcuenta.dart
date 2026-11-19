import 'package:flutter/material.dart';

import '../components/auth_text_field.dart';
import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/nav_helper.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'iniciosesion.dart';

class Verificarcuenta extends StatefulWidget {
  const Verificarcuenta({
    super.key,
    required this.correo,
    this.mensajeInicial,
    this.emailEnviado,
  });

  final String correo;
  final String? mensajeInicial;
  final bool? emailEnviado;

  @override
  State<Verificarcuenta> createState() => _VerificarcuentaState();
}

class _VerificarcuentaState extends State<Verificarcuenta> {
  late final TextEditingController _correo;
  final _codigo = TextEditingController();
  bool _cargando = false;
  bool _reenviando = false;
  String? _error;
  late String? _mensajeEstado;
  late bool _mensajeEsError;

  @override
  void initState() {
    super.initState();
    _correo = TextEditingController(text: widget.correo);
    _mensajeEstado = widget.mensajeInicial;
    _mensajeEsError = widget.emailEnviado == false;
  }

  @override
  void dispose() {
    _correo.dispose();
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _verificar() async {
    final correo = _correo.text.trim().toLowerCase();
    final codigo = _codigo.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo)) {
      setState(() => _error = 'Ingresa un correo válido.');
      return;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(codigo)) {
      setState(() => _error = 'Ingresa el código de 6 dígitos.');
      return;
    }
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final response = await ApiService.post(ApiRoutes.verificarCuenta, {
        'correo': correo,
        'codigo': codigo,
      });
      if (!mounted) return;
      final token = response['token'];
      final usuario = response['usuario'];
      if (token is String && token.isNotEmpty && usuario is Map) {
        await SessionService.instancia.setSession(
          token: token,
          usuario: Map<String, dynamic>.from(usuario),
        );
        if (!mounted) return;
        irHomePorRol(context);
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const Iniciosesion()),
          (r) => false,
        );
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo verificar la cuenta.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _reenviar() async {
    final correo = _correo.text.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo)) {
      setState(() => _error = 'Ingresa un correo válido.');
      return;
    }
    setState(() {
      _reenviando = true;
      _error = null;
    });
    try {
      final response = await ApiService.post(
        ApiRoutes.reenviarCodigoVerificacion,
        {'correo': correo},
      );
      if (!mounted) return;
      setState(() {
        _mensajeEstado =
            response['mensaje']?.toString() ?? 'Código reenviado a tu correo.';
        _mensajeEsError = false;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _mensajeEstado = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'No se pudo reenviar el código. Inténtalo de nuevo.';
          _mensajeEstado = null;
        });
      }
    } finally {
      if (mounted) setState(() => _reenviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'VERIFICAR CUENTA', showBack: true),
              const SizedBox(height: 20),
              if (_mensajeEstado != null) ...[
                Text(
                  _mensajeEstado!,
                  style: TextStyle(
                    color: _mensajeEsError
                        ? Colors.orangeAccent
                        : Colors.lightGreenAccent,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              AuthTextField(
                controller: _correo,
                hint: 'Correo',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),
              AuthTextField(
                controller: _codigo,
                hint: 'Código de 6 dígitos',
                keyboardType: TextInputType.number,
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: Colors.redAccent)),
              ],
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'VERIFICAR',
                loading: _cargando,
                onPressed: _verificar,
              ),
              TextButton(
                onPressed: _reenviando || _cargando ? null : _reenviar,
                child: Text(
                  _reenviando ? 'REENVIANDO...' : 'Reenviar código',
                  style: TextStyle(
                    color: Colors.white70,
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
}
