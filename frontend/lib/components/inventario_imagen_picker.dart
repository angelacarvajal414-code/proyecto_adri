import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_theme.dart';

/// Galería / cámara + vista previa y botón eliminar.
class InventarioImagenPicker extends StatelessWidget {
  const InventarioImagenPicker({
    super.key,
    required this.bytes,
    required this.onChanged,
    this.imagenUrl,
  });

  final Uint8List? bytes;
  final String? imagenUrl;
  final ValueChanged<({Uint8List bytes, String nombre})?> onChanged;

  Future<void> _elegir(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 85,
    );
    if (file == null) return;
    final data = await file.readAsBytes();
    onChanged((bytes: data, nombre: file.name));
  }

  void _mostrarOpciones(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading:
                  const Icon(Icons.photo_library, color: AppColors.primary),
              title: const Text(
                'Galería',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _elegir(context, ImageSource.gallery);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_camera, color: AppColors.primary),
              title: const Text(
                'Cámara',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _elegir(context, ImageSource.camera);
              },
            ),
            if (bytes != null || (imagenUrl != null && imagenUrl!.isNotEmpty))
              ListTile(
                leading:
                    const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: const Text(
                  'Quitar imagen',
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  onChanged(null);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tieneLocal = bytes != null;
    final tieneRemota =
        !tieneLocal && imagenUrl != null && imagenUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Imagen',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () => _mostrarOpciones(context),
          child: Container(
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              border: Border.all(color: AppColors.cardBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: !tieneLocal && !tieneRemota
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_outlined,
                          color: AppColors.primary, size: 40),
                      SizedBox(height: 8),
                      Text(
                        'Galería o cámara',
                        style: TextStyle(color: Colors.white54),
                      ),
                    ],
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      if (tieneLocal)
                        Image.memory(bytes!, fit: BoxFit.cover)
                      else
                        Image.network(
                          imagenUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.broken_image,
                                color: Colors.white38),
                          ),
                        ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Material(
                          color: Colors.black54,
                          shape: const CircleBorder(),
                          child: IconButton(
                            tooltip: 'Eliminar imagen',
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => onChanged(null),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: TextButton.icon(
                          onPressed: () => _mostrarOpciones(context),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.black54,
                          ),
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text('Cambiar'),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}
