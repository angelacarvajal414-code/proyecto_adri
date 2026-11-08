import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

Future<bool> confirmarEliminar(
  BuildContext context, {
  String titulo = 'Eliminar',
  String mensaje = '¿Continuar?',
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.cardDark,
      title: Text(titulo, style: const TextStyle(color: Colors.white)),
      content: Text(mensaje, style: const TextStyle(color: Colors.white70)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('CANCELAR'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text(
            'ELIMINAR',
            style: TextStyle(color: Colors.redAccent),
          ),
        ),
      ],
    ),
  );
  return ok == true;
}
