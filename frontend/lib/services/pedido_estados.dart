class PedidoEstados {
  static const flujo = [
    'Pendiente',
    'Preparando',
    'Listo',
    'En camino',
    'Entregado',
  ];

  static String? siguiente(String estadoActual) {
    final indice = flujo.indexWhere(
      (estado) => estado.toLowerCase() == estadoActual.trim().toLowerCase(),
    );
    if (indice < 0 || indice == flujo.length - 1) return null;
    return flujo[indice + 1];
  }
}
