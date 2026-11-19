import 'package:flutter/material.dart';

import '../components/admin_menu_tile.dart';
import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'iniciosesion.dart';
import 'menu.dart';
import 'mesas.dart';
import 'pedidos_mesero.dart';
import 'perfil_mesero.dart';

/// Home del mesero: misma estructura de tiles que el panel admin.
class PanelMesero extends StatelessWidget {
  const PanelMesero({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;

  void _go(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final nombre =
        usuario?['nombre']?.toString() ?? SessionService.instancia.nombre;
    final t = token;
    final u = usuario;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const ScreenHeader(title: 'PANEL MESERO'),
            Text(
              '¡Hola, $nombre!',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            const Text(
              'Gestiona mesas, pedidos y consulta el menú.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 20),
            AdminMenuTile(
              icon: Icons.restaurant_menu,
              title: 'Menú',
              onTap: () => _go(context, Menu(token: t, usuario: u)),
            ),
            AdminMenuTile(
              icon: Icons.table_bar,
              title: 'Mesas',
              onTap: () => _go(context, MesasScreen(token: t, usuario: u)),
            ),
            AdminMenuTile(
              icon: Icons.receipt_long,
              title: 'Pedidos',
              onTap: () => _go(context, PedidosMesero(token: t, usuario: u)),
            ),
            AdminMenuTile(
              icon: Icons.person_outline,
              title: 'Mi perfil',
              onTap: () => _go(context, PerfilMesero(token: t, usuario: u)),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'CERRAR SESIÓN',
              onPressed: () async {
                await SessionService.instancia.clear();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const Iniciosesion()),
                  (r) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
