import 'package:flutter/material.dart';
import '../services/pedido_estados.dart';
import '../theme/app_theme.dart';

class PedidoAdminTile extends StatelessWidget {
  const PedidoAdminTile({
    super.key,
    required this.pedido,
    required this.onAvanzar,
  });

  final Map<String, dynamic> pedido;
  final void Function(String siguiente) onAvanzar;

  @override
  Widget build(BuildContext context) {
    final estado = PedidoEstados.normalizar(pedido['estado']?.toString());
    final etiqueta = PedidoEstados.etiqueta(estado);
    final siguiente = PedidoEstados.siguiente(estado);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pedido #${pedido['id']}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Total: \$${pedido['total'] ?? 0} · $etiqueta',
            style: const TextStyle(color: Colors.white70),
          ),
          if (siguiente != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => onAvanzar(siguiente),
                style: AppTheme.primaryButtonStyle(height: 40),
                child: Text(
                  '→ ${PedidoEstados.etiqueta(siguiente)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
