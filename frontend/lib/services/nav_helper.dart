import 'package:flutter/material.dart';

import '../pantallas/cocina_pedidos.dart';
import '../pantallas/iniciosesion.dart';
import '../pantallas/menu.dart';
import '../pantallas/panel_admin.dart';
import '../pantallas/panel_mesero.dart';
import 'session_service.dart';

/// Navega a la home según el rol del usuario autenticado.
void irHomePorRol(BuildContext context) {
  final session = SessionService.instancia;
  final token = session.token;
  final usuario = session.usuario;

  Widget home;
  if (!session.isLoggedIn) {
    home = const Iniciosesion();
  } else if (session.isAdmin) {
    home = PanelAdmin(token: token, usuario: usuario);
  } else if (session.isCocina) {
    home = CocinaPedidos(token: token, usuario: usuario);
  } else if (session.isMesero) {
    home = PanelMesero(token: token, usuario: usuario);
  } else {
    home = Menu(token: token, usuario: usuario);
  }

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => home),
    (route) => false,
  );
}
