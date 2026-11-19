class ProductoAdminHelpers {
  static int stockDe(Map p) =>
      num.tryParse(p['stock']?.toString() ?? '')?.toInt() ?? 0;

  static int stockMinimoDe(Map p) =>
      num.tryParse(p['stock_minimo']?.toString() ?? '')?.toInt() ?? 5;

  static bool stockBajo(Map p) => stockDe(p) <= stockMinimoDe(p);

  static List<Map<String, dynamic>> filtrarInventario({
    required List<Map<String, dynamic>> productos,
    required int pestana,
    required int? categoriaId,
    required String? nombreCategoria,
  }) {
    return productos.where((producto) {
      final coincideStock = switch (pestana) {
        1 => stockBajo(producto),
        2 => stockDe(producto) == 0,
        _ => true,
      };
      return coincideStock &&
          perteneceCategoria(producto, categoriaId, nombreCategoria);
    }).toList();
  }

  static String nombreDe(Map p) {
    final raw = p['nombre']?.toString().trim();
    if (raw != null && raw.isNotEmpty) return raw;
    return 'Sin nombre';
  }

  static bool perteneceCategoria(Map p, int? categoriaId, String? nombreCat) {
    final nombreBuscado = _normalizarTexto(nombreCat);
    if (categoriaId == null && nombreBuscado.isEmpty) {
      return true;
    }

    final categoriaRaw = p['categoria'] ?? p['categorias'];
    final categoria = categoriaRaw is Map ? categoriaRaw : null;
    final idRaw = p['categoria_id'] ??
        p['id_categoria'] ??
        p['categoriaId'] ??
        categoria?['id'] ??
        categoria?['categoria_id'];
    final productoCategoriaId = int.tryParse(idRaw?.toString() ?? '');
    if (categoriaId != null && productoCategoriaId != null) {
      return productoCategoriaId == categoriaId;
    }

    final nombreRaw = categoria != null ? categoria['nombre'] : categoriaRaw;
    final nombreProducto = _normalizarTexto(
      nombreRaw ??
          p['categoria_nombre'] ??
          p['nombre_categoria'],
    );
    if (nombreBuscado.isNotEmpty && nombreProducto.isNotEmpty) {
      return nombreProducto == nombreBuscado;
    }
    return false;
  }

  static String _normalizarTexto(dynamic value) =>
      value?.toString().trim().toLowerCase() ?? '';
}
