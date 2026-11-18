class ProductoAdminHelpers {
  static int stockDe(Map p) =>
      num.tryParse(p['stock']?.toString() ?? '')?.toInt() ?? 0;

  static int stockMinimoDe(Map p) =>
      num.tryParse(p['stock_minimo']?.toString() ?? '')?.toInt() ?? 5;

  static bool stockBajo(Map p) => stockDe(p) <= stockMinimoDe(p);

  static String nombreDe(Map p) {
    final raw = p['nombre']?.toString().trim();
    if (raw != null && raw.isNotEmpty) return raw;
    return 'Sin nombre';
  }

  static bool perteneceCategoria(Map p, int? categoriaId, String? nombreCat) {
    if (categoriaId == null && (nombreCat == null || nombreCat.isEmpty)) {
      return true;
    }
    final pid = int.tryParse(
      (p['categoria_id'] ?? p['id_categoria'] ?? p['categoriaId'])
              ?.toString() ??
          '',
    );
    if (categoriaId != null) return pid == categoriaId;
    final pNombre =
        (p['categoria'] ?? p['categoria_nombre'] ?? p['nombre_categoria'])
            ?.toString()
            .trim()
            .toLowerCase();
    if (nombreCat != null && pNombre != null && pNombre.isNotEmpty) {
      return pNombre == nombreCat.toLowerCase();
    }
    return false;
  }
}
