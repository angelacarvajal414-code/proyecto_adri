class PedidoEstados {
  static const flujo = ['Preparando', 'En camino', 'Entregado'];
  static const cancelado = 'Cancelado';

  static String? siguiente(String estadoActual) {
    final actual = estadoActual.trim().toLowerCase();
    if (actual.contains('cancel')) return null;
    final indice = flujo.indexWhere((e) => e.toLowerCase() == actual);
    if (indice < 0) {
      if (actual.contains('pend')) return 'Preparando';
      if (actual.contains('listo')) return 'En camino';
      return 'Preparando';
    }
    if (indice >= flujo.length - 1) return null;
    return flujo[indice + 1];
  }

  static bool esEntregado(String estado) {
    return estado.toLowerCase().contains('entreg');
  }
}
