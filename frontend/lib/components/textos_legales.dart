import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Textos legales resumidos (Ley 1581 de 2012).
class TextosLegales {
  static const terminosTitulo = 'Términos y Condiciones – El Rincón de Adri';
  static const terminosCuerpo =
      'Al crear una cuenta y usar la app El Rincón de Adri, aceptas realizar '
      'pedidos de forma responsable y con datos verídicos para la entrega en '
      'Garzón, Huila.\n\n'
      'Precios, disponibilidad y tiempos de entrega pueden cambiar según la '
      'operación del restaurante.\n\n'
      'Una vez el pedido esté en preparación, no hay cancelaciones ni '
      'reembolsos, salvo error del establecimiento.\n\n'
      'Eres responsable de tu contraseña y del uso de tu cuenta. El Rincón de '
      'Adri puede suspender cuentas por uso indebido o pedidos falsos.';

  static const privacidadTitulo =
      'Política de Privacidad – El Rincón de Adri';
  static const privacidadCuerpo =
      'En cumplimiento de la Ley 1581 de 2012, los datos del registro (nombre, '
      'correo, teléfono y dirección) se almacenan de forma segura y se usan '
      'solo para gestionar pedidos, enviar códigos de verificación y dar '
      'soporte.\n\n'
      'No vendemos ni compartimos tu información con terceros ajenos a la '
      'operación de entrega.\n\n'
      'Como titular, puedes conocer, actualizar, rectificar o solicitar la '
      'eliminación de tus datos por los canales de la app.\n\n'
      'Al aceptar, autorizas el tratamiento de tus datos para estas finalidades.';

  static Future<void> mostrar(
    BuildContext context, {
    required String titulo,
    required String cuerpo,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (_, scroll) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    titulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scroll,
                      child: Text(
                        cuerpo,
                        style: const TextStyle(
                          color: Colors.white70,
                          height: 1.45,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: AppTheme.primaryButtonStyle(height: 48),
                    child: const Text('Entendido'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
