import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';
import 'package:frontend/pantallas/perfilcliente.dart';
import 'package:frontend/services/session_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _tokenWithExpiry(DateTime expiry) {
  final payload = base64Url
      .encode(
        utf8.encode(jsonEncode({'exp': expiry.millisecondsSinceEpoch ~/ 1000})),
      )
      .replaceAll('=', '');
  return 'e30.$payload.signature';
}

void main() {
  test('El manual PDF está incluido como asset válido', () async {
    final pdf = await rootBundle.load('assets/pdf/manual_usuario.pdf');
    final header = String.fromCharCodes(
      pdf.buffer.asUint8List(pdf.offsetInBytes, 4),
    );

    expect(header, '%PDF');
  });

  testWidgets('La app abre con la pantalla de bienvenida', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('INICIAR'), findsOneWidget);
    expect(find.text('EL RINCÓN DE ADRI'), findsOneWidget);
    expect(find.text('BIENVENIDA'), findsOneWidget);
  });

  testWidgets('La app restaura la sesión válida al abrir', (
    WidgetTester tester,
  ) async {
    final token = _tokenWithExpiry(
      DateTime.now().add(const Duration(minutes: 45)),
    );
    SharedPreferences.setMockInitialValues({
      'session_token': token,
      'session_usuario': jsonEncode({
        'id': 42,
        'nombre': 'Usuario de prueba',
        'correo': 'usuario@ejemplo.com',
        'rol': 'mesero',
      }),
      'session_saved_at_ms': DateTime.now()
          .subtract(const Duration(minutes: 20))
          .millisecondsSinceEpoch,
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('PANEL MESERO'), findsOneWidget);
    expect(SessionService.instancia.token, token);
    await SessionService.instancia.clear();
  });

  testWidgets('Una sesión expirada se elimina y abre la bienvenida', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'session_token': _tokenWithExpiry(
        DateTime.now().subtract(const Duration(minutes: 1)),
      ),
      'session_usuario': jsonEncode({'id': 42, 'rol': 'mesero'}),
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('BIENVENIDA'), findsOneWidget);
    expect(SessionService.instancia.token, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('session_token'), isFalse);
    expect(prefs.containsKey('session_usuario'), isFalse);
  });

  test('Cerrar sesión elimina el token y el usuario guardados', () async {
    SharedPreferences.setMockInitialValues({});
    final token = _tokenWithExpiry(
      DateTime.now().add(const Duration(hours: 1)),
    );
    await SessionService.instancia.setSession(
      token: token,
      usuario: {'id': 42, 'rol': 'mesero'},
    );

    await SessionService.instancia.clear();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('session_token'), isFalse);
    expect(prefs.containsKey('session_usuario'), isFalse);
    expect(SessionService.instancia.isLoggedIn, isFalse);
  });

  testWidgets('Olvidé mi contraseña abre recuperación de cuenta', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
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
      expect(find.text('Ayuda'), findsOneWidget);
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

  testWidgets('El perfil prefiere el teléfono actualizado de la sesión', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await SessionService.instancia.setSession(
      token: 'token-de-prueba',
      usuario: {'id': 7, 'telefono': '3001234567'},
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Perfilcliente(usuario: {'id': 7, 'telefono': ''}),
      ),
    );

    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller!.text,
      '3001234567',
    );
    await SessionService.instancia.clear();
  });

  testWidgets('El perfil abre el manual PDF y la confirmación', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Perfilcliente()));

    await tester.tap(find.text('Ayuda'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Manual de usuario (PDF)'), findsOneWidget);
    await tester.pageBack();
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
