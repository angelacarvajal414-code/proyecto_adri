import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/carrito_service.dart';

void main() {
  final carrito = CarritoService.instancia;

  setUp(carrito.limpiar);

  test('agrega productos, incrementa cantidades y calcula el total', () {
    final arroz = {
      'id': 4,
      'productos': {'nombre': 'Arroz con pollo', 'precio': 24000},
    };

    carrito.agregar(arroz);
    carrito.agregar(arroz);

    expect(carrito.cantidadTotal, 2);
    expect(carrito.items.single.menuId, 4);
    expect(carrito.items.single.cantidad, 2);
    expect(carrito.total, 48000);
  });

  test('resta una unidad y elimina el producto al llegar a cero', () {
    final arroz = {
      'id': 4,
      'productos': {'nombre': 'Arroz con pollo', 'precio': 24000},
    };

    carrito.agregar(arroz);
    carrito.agregar(arroz);
    carrito.cambiarCantidad(4, carrito.items.single.cantidad - 1);

    expect(carrito.items.single.cantidad, 1);
    carrito.cambiarCantidad(4, carrito.items.single.cantidad - 1);
    expect(carrito.items, isEmpty);
  });

  test('elimina el producto completo del carrito', () {
    final arroz = {
      'id': 4,
      'productos': {'nombre': 'Arroz con pollo', 'precio': 24000},
    };

    carrito.agregar(arroz);
    carrito.agregar(arroz);
    carrito.eliminar(4);

    expect(carrito.items, isEmpty);
  });
}
