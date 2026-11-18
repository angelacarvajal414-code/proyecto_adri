import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GestionMenuSyncButton extends StatelessWidget {
  const GestionMenuSyncButton({
    super.key,
    required this.sincronizando,
    required this.onPressed,
  });

  final bool sincronizando;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SizedBox(
        width: double.infinity,
        height: 46,
        child: ElevatedButton.icon(
          onPressed: sincronizando ? null : onPressed,
          style: AppTheme.primaryButtonStyle(height: 46),
          icon: sincronizando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.playlist_add),
          label: Text(
            sincronizando ? 'SINCRONIZANDO...' : 'SINCRONIZAR PRODUCTOS',
          ),
        ),
      ),
    );
  }
}
