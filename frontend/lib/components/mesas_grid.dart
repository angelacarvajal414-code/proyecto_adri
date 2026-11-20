import 'package:flutter/material.dart';

import 'mesa_tile.dart';

/// Grid de mesas con columnas adaptativas.
class MesasGrid extends StatelessWidget {
  const MesasGrid({
    super.key,
    required this.mesas,
    required this.onTapMesa,
  });

  final List<Map<String, dynamic>> mesas;
  final void Function(Map<String, dynamic> mesa) onTapMesa;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 700
            ? 4
            : c.maxWidth >= 480
                ? 3
                : 2;
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          itemCount: mesas.length,
          itemBuilder: (_, i) {
            final m = mesas[i];
            return MesaTile(
              numero: '${m['numero'] ?? m['id']}',
              estado: m['estado']?.toString() ?? 'Libre',
              capacidad: m['capacidad']?.toString(),
              onTap: () => onTapMesa(m),
            );
          },
        );
      },
    );
  }
}
