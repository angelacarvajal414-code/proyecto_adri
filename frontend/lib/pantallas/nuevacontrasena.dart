import 'package:flutter/material.dart';

import '../components/auth_text_field.dart';
import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'iniciosesion.dart';

class Nuevacontrasena extends StatefulWidget {
  const Nuevacontrasena({
    super.key,
    required this.correo,
    required this.codigo,
  });

  final String correo;
  final String codigo;

  @override
  State<Nuevacontrasena> createState() => _NuevacontrasenaState();
}

class _NuevacontrasenaState extends State<Nuevacontrasena> {
  final _pass1 = TextEditingController();
  final _pass2 = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _pass1.dispose();
    _pass2.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_pass1.text.length < 6) {
      setState(() => _error = 'La contraseña debe tener mínimo 6 caracteres.');
      return;
    }
    if (_pass1.text != _pass2.text) {
      setState(() => _error = 'Las contraseñas no coinciden.');
      return;
    }
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      await ApiService.post(ApiRoutes.verifyCode, {
        'correo': widget.correo.trim().toLowerCase(),
        'codigo': widget.codigo,
        'nuevaContrasena': _pass1.text,
      });
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Iniciosesion()),
        (r) => false,
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo cambiar la contraseña.');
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
              const ScreenHeader(title: 'NUEVA CONTRASEÑA', showBack: true),
              const SizedBox(height: 16),
              AppTheme.logo(height: 80),
              const SizedBox(height: 20),
              AuthTextField(
                controller: _pass1,
                hint: 'Nueva contraseña',
                obscure: _obscure1,
                suffix: IconButton(
                  icon: Icon(
                    _obscure1 ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white70,
                  ),
                  onPressed: () => setState(() => _obscure1 = !_obscure1),
                ),
              ),
              const SizedBox(height: 10),
              AuthTextField(
                controller: _pass2,
                hint: 'Confirmar contraseña',
                obscure: _obscure2,
                suffix: IconButton(
                  icon: Icon(
                    _obscure2 ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white70,
                  ),
                  onPressed: () => setState(() => _obscure2 = !_obscure2),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: Colors.redAccent)),
              ],
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'GUARDAR',
                loading: _cargando,
                onPressed: _guardar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
