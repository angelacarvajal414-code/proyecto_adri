import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';
import 'package:frontend/pantallas/perfilcliente.dart';

void main() {
  testWidgets('La app abre con la pantalla de bienvenida', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('INICIAR'), findsOneWidget);
    expect(find.text('EL RINCÓN DE ADRI'), findsOneWidget);
    expect(find.text('BIENVENIDA'), findsOneWidget);
  });

  testWidgets('Olvidé mi contraseña abre recuperación de cuenta', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('INICIAR'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Olvidé mi contraseña'));
    await tester.pumpAndSettle();

    expect(find.text('RECUPERAR CUENTA'), findsOneWidget);
  });

  testWidgets(
    'La pantalla de perfil cliente muestra campos vacíos y editables',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: Perfilcliente()));

      expect(find.text('MI PERFIL'), findsOneWidget);
      expect(find.text('Nombre'), findsOneWidget);
      expect(find.text('Correo'), findsOneWidget);
      expect(find.text('Teléfono'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(3));
      expect(
        tester.widget<TextField>(find.byType(TextField).first).enabled ?? true,
        isTrue,
      );
      expect(find.text('GUARDAR'), findsOneWidget);
      expect(find.text('CERRAR SESIÓN'), findsOneWidget);
    },
  );
}
