import 'package:flutter/material.dart';

import '../services/mesero_service.dart';
import '../theme/app_theme.dart';

/// Valor especial devuelto por el sheet cuando el usuario elige eliminar.
const kAccionEliminarMesa = '__eliminar__';

/// Bottom sheet: estados de mesa + opción Eliminar (al final).
/// Devuelve el estado elegido, [kAccionEliminarMesa] o null si cancela.
Future<String?> mostrarSelectorEstadoMesa(
  BuildContext context,
  String actual, {
  bool puedeEliminar = false,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.cardDark,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Cambiar estado',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          for (final e in MeseroService.estadosMesa)
            ListTile(
              title: Text(
                e,
                style: TextStyle(
                  color: e.toLowerCase() == actual.toLowerCase()
                      ? AppColors.primary
                      : Colors.white,
                ),
              ),
              onTap: () => Navigator.pop(ctx, e),
            ),
          if (puedeEliminar) ...[
            const Divider(color: Colors.white12, height: 1),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
              title: const Text(
                'Eliminar mesa',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () => Navigator.pop(ctx, kAccionEliminarMesa),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    ),
  );
}

Future<int?> mostrarDialogoNumeroMesa(BuildContext context) async {
  final c = TextEditingController();
  final numero = await showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.cardDark,
      title: const Text('Añadir mesa', style: TextStyle(color: Colors.white)),
      content: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          labelText: 'Número',
          labelStyle: TextStyle(color: Colors.white70),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('NO')),
        TextButton(
          onPressed: () {
            final n = int.tryParse(c.text.trim());
            if (n != null && n > 0) Navigator.pop(ctx, n);
          },
          child: const Text('AÑADIR'),
        ),
      ],
    ),
  );
  c.dispose();
  return numero;
}
