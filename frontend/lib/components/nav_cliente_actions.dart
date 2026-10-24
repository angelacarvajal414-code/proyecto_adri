import 'package:flutter/material.dart';

import '../pantallas/carrito.dart';
import '../pantallas/inicio.dart';
import '../pantallas/menu.dart';
import '../pantallas/pedidos.dart';
import '../pantallas/perfilcliente.dart';
import '../pantallas/registro.dart';

/// Navegación compartida del cliente (bottom nav).
void navegarCliente(
  BuildContext context, {
  required int index,
  required int currentIndex,
  String? token,
  Map<String, dynamic>? usuario,
}) {
  if (index == currentIndex) return;

  if (index == 0) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => Home(usuario: usuario, token: token),
      ),
    );
    return;
  }

  if (index == 1) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => Menu(usuario: usuario, token: token),
      ),
    );
    return;
  }

  if (index == 2) {
    if (token == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const Registro()),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Carrito(token: token, usuario: usuario),
      ),
    );
    return;
  }

  if (index == 3) {
    if (token == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const Registro()),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => Pedidos(token: token)),
    );
    return;
  }

  if (index == 4) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Perfilcliente(usuario: usuario, token: token),
      ),
    );
  }
}
