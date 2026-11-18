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
      expect(find.text('Nombre'), findsNWidgets(2));
      expect(find.text('Correo electrónico'), findsOneWidget);
      expect(find.text('Teléfono'), findsNWidgets(2));
      expect(find.byType(TextField), findsNWidgets(3));
      expect(
        tester.widget<TextField>(find.byType(TextField).first).enabled ?? true,
        isTrue,
      );
      expect(find.text('GUARDAR'), findsOneWidget);
      expect(find.text('CERRAR SESIÓN'), findsOneWidget);
      expect(find.text('Ayuda (PDF)'), findsOneWidget);
      expect(find.text('ELIMINAR CUENTA'), findsOneWidget);
    },
  );

  testWidgets('Teléfono acepta un valor inicial vacío o nulo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Perfilcliente(usuario: {'id': 1, 'telefono': null}),
      ),
    );

    final campoTelefono = tester.widget<TextField>(find.byType(TextField).last);
    expect(campoTelefono.keyboardType, TextInputType.phone);
    expect(campoTelefono.controller!.text, isEmpty);

    await tester.pumpWidget(
      const MaterialApp(
        home: Perfilcliente(usuario: {'id': 1, 'telefono': ''}),
      ),
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller!.text,
      isEmpty,
    );
  });

  testWidgets('El perfil abre los modales de ayuda y confirmación', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Perfilcliente()));

    await tester.tap(find.text('Ayuda (PDF)'));
    await tester.pumpAndSettle();
    expect(find.text('Ayuda - Mi perfil.pdf'), findsOneWidget);
    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('ELIMINAR CUENTA'));
    await tester.tap(find.text('ELIMINAR CUENTA'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmar eliminación'), findsOneWidget);
    expect(
      find.text(
        '¿Estás seguro de que deseas eliminar tu cuenta? Esta acción es '
        'permanente.',
      ),
      findsOneWidget,
    );
    expect(find.text('CANCELAR'), findsOneWidget);
    expect(find.text('ACEPTAR'), findsOneWidget);
    await tester.tap(find.text('CANCELAR'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmar eliminación'), findsNothing);
  });
}
