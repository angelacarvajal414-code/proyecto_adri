import 'package:flutter/material.dart';

import '../components/auth_text_field.dart';
import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'nuevacontrasena.dart';

class RecuperarCuenta extends StatefulWidget {
  final String correoInicial;
  const RecuperarCuenta({super.key, this.correoInicial = ''});

  @override
  State<RecuperarCuenta> createState() => _RecuperarCuentaState();
}

class _RecuperarCuentaState extends State<RecuperarCuenta> {
  late final TextEditingController _correo;
  final _codigo = TextEditingController();
  bool _codigoEnviado = false;
  bool _cargando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _correo = TextEditingController(text: widget.correoInicial);
  }

  @override
  void dispose() {
    _correo.dispose();
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _solicitar() async {
    final correo = _correo.text.trim().toLowerCase();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(correo)) {
      setState(() => _error = 'Ingresa un correo válido.');
      return;
    }
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      await ApiService.post(ApiRoutes.forgotPassword, {'correo': correo});
      if (!mounted) return;
      _correo.text = correo;
      setState(() => _codigoEnviado = true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo conectar con el servidor.');
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _irNuevaPass() async {
    final codigo = _codigo.text.trim();
    final correo = _correo.text.trim().toLowerCase();
    if (!RegExp(r'^\d{6}$').hasMatch(codigo)) {
      setState(() => _error = 'Ingresa un código válido de 6 dígitos.');
      return;
    }
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      // Valida el código en el servidor ANTES de pasar a nueva contraseña.
      await ApiService.post(ApiRoutes.validateCode, {
        'correo': correo,
        'codigo': codigo,
      });
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Nuevacontrasena(correo: correo, codigo: codigo),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo verificar el código.');
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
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
              const ScreenHeader(title: 'RECUPERAR CUENTA', showBack: true),
              const SizedBox(height: 20),
              AuthTextField(
                controller: _correo,
                hint: 'Correo',
                keyboardType: TextInputType.emailAddress,
              ),
              if (_codigoEnviado) ...[
                const SizedBox(height: 10),
                AuthTextField(
                  controller: _codigo,
                  hint: 'Código de verificación',
                  keyboardType: TextInputType.number,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: Colors.redAccent)),
              ],
              const SizedBox(height: 16),
              PrimaryButton(
                label: _codigoEnviado ? 'CONTINUAR' : 'ENVIAR CÓDIGO',
                loading: _cargando,
                onPressed: _codigoEnviado ? _irNuevaPass : _solicitar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
