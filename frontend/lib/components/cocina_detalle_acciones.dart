import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CocinaDetalleAcciones extends StatelessWidget {
  const CocinaDetalleAcciones({
    super.key,
    required this.busy,
    required this.puedeAceptar,
    required this.puedeListo,
    required this.puedeDenegar,
    required this.onAceptar,
    required this.onListo,
    required this.onDenegar,
  });

  final bool busy;
  final bool puedeAceptar;
  final bool puedeListo;
  final bool puedeDenegar;
  final VoidCallback onAceptar;
  final VoidCallback onListo;
  final VoidCallback onDenegar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (puedeAceptar)
            ElevatedButton(
              onPressed: busy ? null : onAceptar,
              style: AppTheme.primaryButtonStyle(height: 48),
              child: const Text('ACEPTAR'),
            ),
          if (puedeListo) ...[
            if (puedeAceptar) const SizedBox(height: 8),
            ElevatedButton(
              onPressed: busy ? null : onListo,
              style: AppTheme.primaryButtonStyle(height: 48),
              child: const Text('LISTO'),
            ),
          ],
          if (puedeDenegar) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: busy ? null : onDenegar,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: const BorderSide(color: Colors.redAccent),
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('DENEGAR'),
            ),
          ],
        ],
      ),
    );
  }
}
