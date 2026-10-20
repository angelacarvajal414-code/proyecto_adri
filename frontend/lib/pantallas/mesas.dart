import 'package:flutter/material.dart';

import '../components/loading_view.dart';
import '../components/screen_header.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'cocina_pedidos.dart';
import 'iniciosesion.dart';
import 'perfil_mesero.dart';

class MesasScreen extends StatefulWidget {
  const MesasScreen({super.key, this.token, this.usuario});

  final String? token;
  final Map<String, dynamic>? usuario;

  @override
  State<MesasScreen> createState() => _MesasScreenState();
}

class _MesasScreenState extends State<MesasScreen> {
  late Future<List<Map<String, dynamic>>> _mesas;

  @override
  void initState() {
    super.initState();
    _mesas = _cargar();
  }

  Future<List<Map<String, dynamic>>> _cargar() async {
    try {
      final r = await ApiService.get(ApiRoutes.mesas);
      final datos = r['mesas'] ?? r['data'];
      if (datos is List) {
        return datos
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return List.generate(
      8,
      (i) => {
        'id': i + 1,
        'numero': i + 1,
        'estado': i % 3 == 0 ? 'ocupada' : 'libre',
        'capacidad': 4,
      },
    );
  }

  Color _color(String e) {
    final s = e.toLowerCase();
    if (s.contains('ocup')) return Colors.redAccent;
    if (s.contains('reserv')) return Colors.orangeAccent;
    return AppColors.available;
  }

  @override
  Widget build(BuildContext context) {
    final esMesero = SessionService.instancia.isMesero;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'MESAS',
              showBack: !esMesero,
              trailing: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PerfilMesero(
                        token: widget.token,
                        usuario: widget.usuario,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.person, color: Colors.white70),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _mesas,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  final list = snap.data ?? [];
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      setState(() => _mesas = _cargar());
                      await _mesas;
                    },
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final m = list[i];
                        final estado = m['estado']?.toString() ?? 'libre';
                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.cardDark,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _color(estado), width: 2),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Mesa ${m['numero'] ?? m['id']}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                estado.toUpperCase(),
                                style: TextStyle(
                                  color: _color(estado),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Cap. ${m['capacidad'] ?? 4}',
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            if (esMesero)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CocinaPedidos(
                              token: widget.token,
                              usuario: widget.usuario,
                            ),
                          ),
                        );
                      },
                      style: AppTheme.primaryButtonStyle(height: 48),
                      child: const Text('VER PEDIDOS'),
                    ),
                    TextButton(
                      onPressed: () {
                        SessionService.instancia.clear();
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const Iniciosesion()),
                          (r) => false,
                        );
                      },
                      child: const Text(
                        'Cerrar sesión',
                        style: TextStyle(
                          color: Colors.white70,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
