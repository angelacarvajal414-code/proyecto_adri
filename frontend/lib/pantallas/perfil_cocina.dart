import 'package:flutter/material.dart';

import '../components/primary_button.dart';
import '../components/screen_header.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import 'iniciosesion.dart';

class PerfilCocina extends StatelessWidget {
  const PerfilCocina({super.key, this.token, this.usuario});
  final String? token;
  final Map<String, dynamic>? usuario;

  @override
  Widget build(BuildContext context) {
    final u = usuario ?? SessionService.instancia.usuario ?? {};
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const ScreenHeader(title: 'PERFIL COCINA', showBack: true),
              const SizedBox(height: 16),
              AppTheme.logo(height: 90),
              const SizedBox(height: 24),
              _info('Nombre', u['nombre']?.toString() ?? '—'),
              _info('Correo', u['correo']?.toString() ?? '—'),
              _info('Rol', 'COCINA'),
              const Spacer(),
              PrimaryButton(
                label: 'CERRAR SESIÓN',
                onPressed: () {
                  SessionService.instancia.clear();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const Iniciosesion()),
                    (_) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppTheme.radiusInput),
            ),
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
