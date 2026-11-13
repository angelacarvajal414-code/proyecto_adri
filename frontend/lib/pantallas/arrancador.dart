import 'package:flutter/material.dart';

import '../services/nav_helper.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'bienvenida.dart';

/// Arranque: restaura sesión en caché o muestra bienvenida.
class Arrancador extends StatefulWidget {
  const Arrancador({super.key});

  @override
  State<Arrancador> createState() => _ArrancadorState();
}

class _ArrancadorState extends State<Arrancador> {
  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  Future<void> _iniciar() async {
    final ok = await SessionService.instancia.restaurar();
    if (!mounted) return;
    if (ok) {
      irHomePorRol(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Bienvenida()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }
}
