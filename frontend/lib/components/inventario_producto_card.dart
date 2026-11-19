import 'package:flutter/material.dart';
import '../services/producto_admin_service.dart';

class InventarioProductoCard extends StatelessWidget {
  const InventarioProductoCard({
    super.key,
    required this.producto,
    required this.onActualizar,
    required this.onEliminar,
  });

  final Map<String, dynamic> producto;
  final VoidCallback onActualizar;
  final VoidCallback onEliminar;

  @override
  Widget build(BuildContext context) {
    final nombre = ProductoAdminService.nombreDe(producto);
    final stock = ProductoAdminService.stockDe(producto);
    final bajo = ProductoAdminService.stockBajo(producto);
    final img = producto['imagen_url'] ?? producto['imagen'] ?? producto['foto'];
    final url = img?.toString();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: bajo
              ? Colors.orangeAccent.withOpacity(0.6)
              : Colors.white10,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: _image(url),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 14,
                      color: bajo ? Colors.orangeAccent : Colors.greenAccent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Stock: $stock',
                      style: TextStyle(
                        color: bajo ? Colors.orangeAccent : Colors.greenAccent,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 34,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white10,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: onActualizar,
                          child: const Text(
                            'Actualizar',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 34,
                      height: 34,
                      child: IconButton(
                        tooltip: 'Eliminar insumo',
                        onPressed: onEliminar,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 34,
                          height: 34,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.redAccent.withOpacity(0.12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _image(String? url) {
    if (url == null || url.isEmpty) return _placeholder();
    if (url.startsWith('http')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }
    return Image.asset(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() => Container(
        color: Colors.white.withOpacity(0.05),
        child: const Center(
          child: Icon(Icons.fastfood_outlined, color: Colors.white38, size: 36),
        ),
      );
}
