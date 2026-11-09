import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Botones de la pantalla estado del pedido (cliente).
class EstadoPedidoAcciones extends StatelessWidget {
  const EstadoPedidoAcciones({
    super.key,
    required this.puedeCancelar,
    required this.finalizado,
    required this.cargando,
    required this.onCancelar,
    required this.onReportar,
    required this.onActualizar,
    required this.onVolver,
  });

  final bool puedeCancelar;
  final bool finalizado;
  final bool cargando;
  final VoidCallback onCancelar;
  final VoidCallback onReportar;
  final VoidCallback onActualizar;
  final VoidCallback onVolver;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!finalizado) ...[
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: cargando ? null : onReportar,
              style: AppTheme.primaryButtonStyle(height: 48),
              child: const Text('REPORTAR RETRASO'),
            ),
          ),
          const SizedBox(height: 10),
        ],
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: cargando ? null : onActualizar,
            style: AppTheme.primaryButtonStyle(height: 48),
            child: const Text('ACTUALIZAR'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: onVolver,
            style: AppTheme.primaryButtonStyle(height: 48),
            child: const Text('VOLVER AL MENÚ'),
          ),
        ),
        if (puedeCancelar) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: cargando ? null : onCancelar,
            child: const Text(
              'Cancelar pedido',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
