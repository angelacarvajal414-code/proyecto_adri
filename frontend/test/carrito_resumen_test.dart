import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/components/carrito_resumen.dart';

void main() {
  testWidgets('permite abrir la lista y seleccionar una mesa con ID UUID', (
    WidgetTester tester,
  ) async {
    String? mesaElegida;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: CarritoResumen(
                total: 7500,
                mesaSeleccionada: 'mesa-uuid-4',
                mesas: [
                  {'id': 'mesa-uuid-4', 'numero': 4},
                  {'id': 'mesa-uuid-7', 'numero': 7},
                ],
                cargandoMesas: false,
                onMesaChanged: (id) => mesaElegida = id,
                onConfirmar: () {},
                enviando: false,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mesa 4'));
    await tester.pumpAndSettle();

    expect(find.text('Mesa 7'), findsOneWidget);

    await tester.tap(find.text('Mesa 7'));
    await tester.pumpAndSettle();

    expect(mesaElegida, 'mesa-uuid-7');
  });
}
