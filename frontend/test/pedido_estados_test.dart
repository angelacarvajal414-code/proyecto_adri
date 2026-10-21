import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/pedido_estados.dart';

void main() {
  test('avanza cada estado solo al siguiente paso del flujo', () {
    expect(PedidoEstados.siguiente('Pendiente'), 'Preparando');
    expect(PedidoEstados.siguiente('Preparando'), 'Listo');
    expect(PedidoEstados.siguiente('Listo'), 'En camino');
    expect(PedidoEstados.siguiente('En camino'), 'Entregado');
  });

  test('no permite avanzar desde el estado final o uno desconocido', () {
    expect(PedidoEstados.siguiente('Entregado'), isNull);
    expect(PedidoEstados.siguiente('Cancelado'), isNull);
  });

  test('reconoce estados ignorando mayúsculas y espacios externos', () {
    expect(PedidoEstados.siguiente('  listo '), 'En camino');
  });
}
