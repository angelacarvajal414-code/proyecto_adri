/// Flujo oficial (backend):
/// Pendiente → Preparando → Listo → En camino → Entregado
/// Cancelado solo desde Pendiente (mesero).
class PedidoEstados {
  static const pendiente = 'Pendiente';
  static const preparando = 'Preparando';
  static const listo = 'Listo';
  static const enCamino = 'En camino';
  static const entregado = 'Entregado';
  static const cancelado = 'Cancelado';

  static const flujoCliente = [
    pendiente,
    preparando,
    listo,
    enCamino,
    entregado,
  ];

  static String normalizar(String? estado) {
    final e = (estado ?? '').trim().toLowerCase();
    if (e.contains('cancel')) return cancelado;
    if (e.contains('entreg')) return entregado;
    if (e.contains('camino')) return enCamino;
    if (e.contains('listo')) return listo;
    if (e.contains('prep')) return preparando;
    if (e.contains('pend')) return pendiente;
    return estado?.trim().isNotEmpty == true ? estado!.trim() : pendiente;
  }

  /// Mensaje legible para el cliente según el estado.
  static String mensajeCliente(String? estado) {
    switch (normalizar(estado)) {
      case pendiente:
        return 'Tu pedido fue recibido. Esperando confirmación del mesero.';
      case preparando:
        return 'El mesero aceptó el pedido. Cocina lo está preparando.';
      case listo:
        return 'Tu pedido está listo. El mesero lo retirará en breve.';
      case enCamino:
        return 'El mesero va en camino a tu mesa.';
      case entregado:
        return 'Pedido entregado. ¡Buen provecho!';
      case cancelado:
        return 'Este pedido fue cancelado.';
      default:
        return 'Consultando estado del pedido…';
    }
  }

  static bool esFinal(String estado) {
    final n = normalizar(estado);
    return n == entregado || n == cancelado;
  }

  static bool esPendiente(String estado) => normalizar(estado) == pendiente;
  static bool esPreparando(String estado) => normalizar(estado) == preparando;
  static bool esListo(String estado) => normalizar(estado) == listo;
  static bool esEnCamino(String estado) => normalizar(estado) == enCamino;
  static bool esEntregado(String estado) => normalizar(estado) == entregado;

  static String? siguiente(String estadoActual) {
    switch (normalizar(estadoActual)) {
      case pendiente:
        return preparando;
      case preparando:
        return listo;
      case listo:
        return enCamino;
      case enCamino:
        return entregado;
      default:
        return null;
    }
  }

  static List<({String label, String estado})> accionesMesero(
    String estadoActual,
  ) {
    final n = normalizar(estadoActual);
    if (n == pendiente) {
      return [
        (label: 'Aceptar → Cocina', estado: preparando),
        (label: 'Cancelar', estado: cancelado),
      ];
    }
    if (n == listo) {
      return [(label: 'Retirar → En camino', estado: enCamino)];
    }
    if (n == enCamino) {
      return [(label: 'Entregar al cliente', estado: entregado)];
    }
    return const [];
  }

  static String? accionCocina(String estadoActual) {
    if (esPreparando(estadoActual)) return listo;
    return null;
  }

  static int indiceTimeline(String estado) {
    final n = normalizar(estado);
    if (n == cancelado) return -1;
    final i = flujoCliente.indexOf(n);
    return i < 0 ? 0 : i;
  }
}
