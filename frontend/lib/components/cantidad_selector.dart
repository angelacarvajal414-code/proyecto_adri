import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CantidadSelector extends StatelessWidget {
  const CantidadSelector({
    super.key,
    required this.cantidad,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
  });

  final int cantidad;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _btn(Icons.remove, () {
          if (cantidad > min) onChanged(cantidad - 1);
        }),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '$cantidad',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        _btn(Icons.add, () {
          if (cantidad < max) onChanged(cantidad + 1);
        }),
      ],
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
