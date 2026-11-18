import 'package:flutter/material.dart';

class PasswordRequisitos extends StatelessWidget {
  const PasswordRequisitos({super.key, required this.password});
  final String password;

  @override
  Widget build(BuildContext context) {
    final l6 = password.length >= 6;
    final may = password.contains(RegExp(r'[A-Z]'));
    final num = password.contains(RegExp(r'[0-9]'));
    final sig = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _row('Mínimo 6 caracteres', l6),
        _row('Al menos una mayúscula', may),
        _row('Al menos un número', num),
        _row('Al menos un signo especial (!@#\$...)', sig),
      ],
    );
  }

  Widget _row(String t, bool ok) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle : Icons.circle_outlined,
            size: 14,
            color: ok ? Colors.greenAccent : Colors.green,
          ),
          const SizedBox(width: 6),
          Text(
            t,
            style: TextStyle(
              color: ok ? Colors.greenAccent : Colors.green,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
