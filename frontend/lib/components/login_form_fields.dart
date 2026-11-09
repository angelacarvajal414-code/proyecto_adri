import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LoginFormFields extends StatelessWidget {
  const LoginFormFields({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.ocultarPassword,
    required this.onTogglePassword,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool ocultarPassword;
  final VoidCallback onTogglePassword;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Correo',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: emailController,
          style: const TextStyle(color: Colors.white),
          keyboardType: TextInputType.emailAddress,
          decoration: AppTheme.redInput(hint: 'ana.perez@correo.com'),
        ),
        const SizedBox(height: 14),
        const Text(
          'Contraseña',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: passwordController,
          obscureText: ocultarPassword,
          style: const TextStyle(color: Colors.white),
          decoration: AppTheme.redInput(
            hint: '••••••••',
            suffixIcon: IconButton(
              icon: Icon(
                ocultarPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.white,
              ),
              onPressed: onTogglePassword,
            ),
          ),
        ),
      ],
    );
  }
}
