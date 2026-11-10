import 'package:flutter/material.dart';
import 'cocina_item_tile.dart';

class CocinaItemsList extends StatelessWidget {
  const CocinaItemsList({super.key, required this.items});
  final List<Map<String, dynamic>> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Text(
        'Sin productos en este pedido.',
        style: TextStyle(color: Colors.white54),
      );
    }
    return Column(
      children: items.map((it) => CocinaItemTile(item: it)).toList(),
    );
  }
}
