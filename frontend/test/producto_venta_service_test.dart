import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/producto_venta_service.dart';

void main() {
  group('ProductoVentaService.visibleEnMenu', () {
    test('requiere que menú y producto estén disponibles', () {
      expect(
        ProductoVentaService.visibleEnMenu({
          'disponible': true,
          'productos': {'disponibilidad': true},
        }),
        isTrue,
      );
      expect(
        ProductoVentaService.visibleEnMenu({
          'disponible': true,
          'productos': {'disponibilidad': 'false'},
        }),
        isFalse,
      );
      expect(
        ProductoVentaService.visibleEnMenu({
          'disponible': 'false',
          'productos': {'disponibilidad': true},
        }),
        isFalse,
      );
    });
  });
}
