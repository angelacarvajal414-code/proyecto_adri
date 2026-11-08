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

  /// Timeline visible al cliente.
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

  static bool esFinal(String estado) {
    final n = normalizar(estado);
    return n == entregado || n == cancelado;
  }

  static bool esPendiente(String estado) =>
      normalizar(estado) == pendiente;

  static bool esPreparando(String estado) =>
      normalizar(estado) == preparando;

  static bool esListo(String estado) => normalizar(estado) == listo;

  static bool esEnCamino(String estado) => normalizar(estado) == enCamino;

  static bool esEntregado(String estado) => normalizar(estado) == entregado;

  /// Siguiente estado global (una sola transición).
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

  /// Acciones del mesero sobre un pedido.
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

  /// Acción de cocina: solo Preparando → Listo.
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
