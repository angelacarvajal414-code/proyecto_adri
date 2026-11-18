import 'package:flutter/material.dart';

import 'auth_text_field.dart';
import 'password_requisitos.dart';

/// Campos de contraseña + confirmación + requisitos para la pantalla de registro.
class RegistroPasswordFields extends StatelessWidget {
  const RegistroPasswordFields({
    super.key,
    required this.contrasena,
    required this.confirmar,
    required this.ocultarPass,
    required this.ocultarConfirm,
    required this.onTogglePass,
    required this.onToggleConfirm,
  });

  final TextEditingController contrasena;
  final TextEditingController confirmar;
  final bool ocultarPass;
  final bool ocultarConfirm;
  final VoidCallback onTogglePass;
  final VoidCallback onToggleConfirm;

  Widget _passField({
    required TextEditingController c,
    required String hint,
    required bool obscure,
    required VoidCallback toggle,
  }) {
    return AuthTextField(
      controller: c,
      hint: hint,
      obscure: obscure,
      suffix: IconButton(
        icon: Icon(
          obscure ? Icons.visibility_off : Icons.visibility,
          color: Colors.white70,
        ),
        onPressed: toggle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _passField(
          c: contrasena,
          hint: 'Contraseña',
          obscure: ocultarPass,
          toggle: onTogglePass,
        ),
        PasswordRequisitos(password: contrasena.text),
        const SizedBox(height: 10),
        _passField(
          c: confirmar,
          hint: 'Confirmar contraseña',
          obscure: ocultarConfirm,
          toggle: onToggleConfirm,
        ),
      ],
    );
  }
}
