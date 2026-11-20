import 'dart:typed_data';

import 'producto_admin_service.dart';
import 'producto_venta_service.dart';

class ProductoVentaActions {
  static Future<String> guardar({
    required bool esNuevo,
    required Map<String, dynamic>? item,
    required String nombre,
    required double precio,
    required String descripcion,
    required int stock,
    required bool visibleMenu,
    int? categoriaId,
    Uint8List? imagenBytes,
    String imagenNombre = 'foto.jpg',
  }) async {
    if (esNuevo) {
      await ProductoAdminService.crear(
        nombre: nombre,
        precio: precio,
        descripcion: descripcion,
        stock: stock,
        disponible: true,
        categoriaId: categoriaId,
        imagenBytes: imagenBytes,
        imagenNombre: imagenNombre,
      );
      return 'Producto creado. Sincroniza en Gestión de menú si no aparece.';
    }
    final pid = ProductoVentaService.productoId(item!);
    final mid = ProductoVentaService.menuId(item);
    if (pid == null) throw const FormatException('ID inválido');
    await ProductoVentaService.actualizarProducto(
      productoId: pid,
      nombre: nombre,
      precio: precio,
      descripcion: descripcion,
      stock: stock,
      disponibleProducto: true,
      menuId: mid,
      visibleEnMenu: visibleMenu,
      categoriaId: categoriaId,
      imagenBytes: imagenBytes,
      imagenNombre: imagenNombre,
    );
    return 'Producto actualizado.';
  }

  static Future<String> eliminar(Map<String, dynamic> item) async {
    final mid = ProductoVentaService.menuId(item);
    final pid = ProductoVentaService.productoId(item);
    if (mid == null) {
      throw const FormatException('No se encontró el ID del menú.');
    }
    return ProductoVentaService.eliminarDeVenta(
      menuId: mid,
      productoId: pid,
    );
  }
}
