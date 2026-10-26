import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PedidoMeseroCard extends StatelessWidget {
  const PedidoMeseroCard({
    super.key,
    required this.id,
    required this.estado,
    required this.total,
    this.mesa,
    this.siguiente,
    this.onAvanzar,
  });

  final dynamic id;
  final String estado;
  final dynamic total;
  final dynamic mesa;
  final String? siguiente;
  final VoidCallback? onAvanzar;

  @override
  Widget build(BuildContext context) {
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
            'Pedido #$id',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Mesa ${mesa ?? '—'} · \$${total ?? 0}',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                estado,
                style: const TextStyle(color: Colors.orangeAccent),
              ),
              if (siguiente != null && onAvanzar != null)
                ElevatedButton(
                  onPressed: onAvanzar,
                  style: AppTheme.primaryButtonStyle(height: 36),
                  child: Text(
                    '→ $siguiente',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
