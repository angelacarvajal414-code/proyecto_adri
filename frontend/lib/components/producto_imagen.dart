import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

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
      errorBuilder: (_, __, ___) => _local(nombre, width, height),
    );
  } else if (imagen != null && imagen.startsWith('assets/')) {
    child = Image.asset(
      imagen,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => _local(nombre, width, height),
    );
  } else {
    child = _local(nombre, width, height);
  }
  if (borderRadius != null) {
    return ClipRRect(borderRadius: borderRadius, child: child);
  }
  return child;
}

Widget _local(String nombre, double? w, double? h) {
  return Container(
    width: w,
    height: h,
    color: AppColors.cardDark,
    child: const Center(
      child: Icon(Icons.restaurant, color: Colors.white54),
    ),
  );
}
