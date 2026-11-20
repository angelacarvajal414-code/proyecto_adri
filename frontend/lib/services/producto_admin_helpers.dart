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

  /// Acepta ítem de menú (con productos anidados) o producto plano.
  static bool perteneceCategoria(Map p, int? categoriaId, String? nombreCat) {
    final nombreBuscado = _normalizarTexto(nombreCat);
    if (categoriaId == null && nombreBuscado.isEmpty) return true;

    final productoCategoriaId = categoriaIdDe(p);
    if (categoriaId != null && productoCategoriaId != null) {
      return productoCategoriaId == categoriaId;
    }

    final nombreProducto = _normalizarTexto(nombreCategoriaDe(p));
    if (nombreBuscado.isNotEmpty && nombreProducto.isNotEmpty) {
      return nombreProducto == nombreBuscado;
    }
    return false;
  }

  static int? categoriaIdDe(Map p) {
    final nested = p['productos'];
    final nestedMap = nested is Map ? nested : null;
    final cat = p['categoria'] ??
        p['categorias'] ??
        nestedMap?['categoria'] ??
        nestedMap?['categorias'];
    final catMap = cat is Map ? cat : null;

    final raw = p['categoria_id'] ??
        p['id_categoria'] ??
        p['categoriaId'] ??
        nestedMap?['categoria_id'] ??
        nestedMap?['id_categoria'] ??
        catMap?['id'] ??
        catMap?['categoria_id'] ??
        catMap?['id_categoria'];
    return int.tryParse(raw?.toString() ?? '');
  }

  static String? nombreCategoriaDe(Map p) {
    final nested = p['productos'];
    final nestedMap = nested is Map ? nested : null;
    final cat = p['categoria'] ??
        p['categorias'] ??
        nestedMap?['categoria'] ??
        nestedMap?['categorias'];
    if (cat is Map) return cat['nombre']?.toString();
    if (cat is String) return cat;
    return (p['categoria_nombre'] ??
            p['nombre_categoria'] ??
            nestedMap?['categoria_nombre'])
        ?.toString();
  }

  static String _normalizarTexto(dynamic value) =>
      value?.toString().trim().toLowerCase() ?? '';
}
