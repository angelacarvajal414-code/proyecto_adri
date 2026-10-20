import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PedidoCard extends StatelessWidget {
  const PedidoCard({
    super.key,
    required this.id,
    required this.estado,
    required this.total,
    this.mesa,
    this.fecha,
    this.onTap,
    this.actions,
  });

  final dynamic id;
  final String estado;
  final dynamic total;
  final dynamic mesa;
  final String? fecha;
  final VoidCallback? onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Pedido #$id',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                Text(
                  estado,
                  style: const TextStyle(
                    color: Colors.orangeAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                if (mesa != null) 'Mesa $mesa',
                'Total: \$${total ?? 0}',
                if (fecha != null) fecha!,
              ].join(' · '),
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
            if (actions != null) ...[
              const SizedBox(height: 10),
              actions!,
            ],
          ],
        ),
      ),
    );
  }
}
