import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Resuelve imagen de producto (URL, asset path o nombre local).
Widget productoImagen(
  String? imagen,
  String nombre, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  BorderRadius? borderRadius,
}) {
  Widget child;
  if (imagen != null && imagen.startsWith('http')) {
    child = Image.network(
      imagen,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => _local(nombre, width, height, fit),
    );
  } else if (imagen != null && imagen.startsWith('assets/')) {
    child = Image.asset(
      imagen,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => _local(nombre, width, height, fit),
    );
  } else {
    child = _local(nombre, width, height, fit);
  }

  if (borderRadius != null) {
    return ClipRRect(borderRadius: borderRadius, child: child);
  }
  return child;
}

Widget _local(String nombre, double? width, double? height, BoxFit fit) {
  final n = nombre.toLowerCase();
  final ruta = switch (true) {
    _ when n.contains('arroz') => 'assets/imagenes/arrozpollo.jpg',
    _ when n.contains('bandeja') => 'assets/imagenes/paisita.jpg',
    _ when n.contains('pasta') => 'assets/imagenes/pasta.jpg',
    _ when n.contains('pescado') => 'assets/imagenes/pescadofrito.jpg',
    _ when n.contains('lenteja') => 'assets/imagenes/lentejas.jpg',
    _ when n.contains('ajiaco') => 'assets/imagenes/ajiaco.jpg',
    _ => null,
  };
  if (ruta != null) {
    return Image.asset(
      ruta,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => _placeholder(width, height),
    );
  }
  return _placeholder(width, height);
}

Widget _placeholder(double? width, double? height) {
  return Container(
    width: width,
    height: height,
    color: AppColors.cardDark,
    child: const Center(
      child: Icon(Icons.restaurant, color: Colors.white54, size: 40),
    ),
  );
}
