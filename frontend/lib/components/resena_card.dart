import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ResenaCard extends StatelessWidget {
  const ResenaCard({
    super.key,
    required this.autor,
    required this.calificacion,
    required this.comentario,
    this.onEdit,
    this.onDelete,
  });

  final String autor;
  final int calificacion;
  final String comentario;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              Expanded(
                child: Text(
                  autor,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < calificacion ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          if (comentario.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(comentario, style: const TextStyle(color: Colors.white70)),
          ],
          if (onEdit != null || onDelete != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onEdit != null)
                  TextButton(
                    onPressed: onEdit,
                    child: const Text('Editar',
                        style: TextStyle(color: Colors.white70)),
                  ),
                if (onDelete != null)
                  TextButton(
                    onPressed: onDelete,
                    child: const Text('Eliminar',
                        style: TextStyle(color: Colors.redAccent)),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
