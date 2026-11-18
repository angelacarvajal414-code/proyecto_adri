import 'package:flutter/material.dart';
import '../pantallas/registro.dart';

class LoginLinks extends StatelessWidget {
  const LoginLinks({
    super.key,
    required this.cargando,
    required this.onGoogle,
  });

  final bool cargando;
  final VoidCallback onGoogle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: cargando ? null : onGoogle,
            child: const Text(
              'Iniciar con Google',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                decoration: TextDecoration.underline,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Expanded(
          child: TextButton(
            onPressed: cargando
                ? null
                : () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const Registro()),
                    ),
            child: const Text(
              'Crear cuenta',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                decoration: TextDecoration.underline,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
