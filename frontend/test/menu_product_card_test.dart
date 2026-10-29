import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/components/menu_product_card.dart';

void main() {
  testWidgets('menu product card fits in a mobile grid cell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 164,
              height: 228,
              child: MenuProductCard(
                nombre: 'Bandeja Paisa',
                precio: r'$25000 COP',
                disponible: true,
                imagen: null,
                onTap: () {},
                onPedir: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
