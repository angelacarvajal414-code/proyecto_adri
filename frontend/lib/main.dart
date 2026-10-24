import 'package:flutter/material.dart';

import 'pantallas/carrito.dart';
import 'pantallas/bienvenida.dart';
import 'pantallas/inicio.dart';
import 'pantallas/menu.dart';
import 'pantallas/pedidos.dart';
import 'pantallas/perfilcliente.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const Bienvenida(),
      routes: {
        '/home': (_) => const Home(),
        '/menu': (_) => const Menu(),
        '/carrito': (_) => const Carrito(token: null),
        '/pedidos': (_) => const Pedidos(token: null),
        '/perfil': (_) => const Perfilcliente(),
      },
    );
  }
}
