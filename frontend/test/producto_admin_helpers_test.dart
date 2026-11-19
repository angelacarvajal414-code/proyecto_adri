import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/producto_admin_helpers.dart';

void main() {
  group('ProductoAdminHelpers.perteneceCategoria', () {
    test('compara IDs de categoría numéricos y en texto', () {
      expect(
        ProductoAdminHelpers.perteneceCategoria(
          {'categoria_id': '12'},
          12,
          'Carnes',
        ),
        isTrue,
      );
      expect(
        ProductoAdminHelpers.perteneceCategoria(
          {'categoria_id': 13},
          12,
          'Carnes',
        ),
        isFalse,
      );
    });

    test('usa nombres normalizados cuando falta el ID del producto', () {
      expect(
        ProductoAdminHelpers.perteneceCategoria(
          {'categoria': '  Carnes  '},
          12,
          'carnes',
        ),
        isTrue,
      );
    });

    test('lee la categoría anidada devuelta por la API', () {
      expect(
        ProductoAdminHelpers.perteneceCategoria(
          {
            'categorias': {'id': 12, 'nombre': 'Carnes'},
          },
          12,
          'Carnes',
        ),
        isTrue,
      );
    });
  });

  test('combina el filtro de stock con el de categoría', () {
    final productos = [
      {'id': 1, 'categoria_id': 12, 'stock': 2, 'stock_minimo': 3},
      {'id': 2, 'categoria_id': 12, 'stock': 0, 'stock_minimo': 5},
      {'id': 3, 'categoria_id': 13, 'stock': 0, 'stock_minimo': 5},
      {'id': 4, 'categoria_id': 12, 'stock': 10, 'stock_minimo': 2},
    ];

    final stockBajo = ProductoAdminHelpers.filtrarInventario(
      productos: productos,
      pestana: 1,
      categoriaId: 12,
      nombreCategoria: 'Carnes',
    );
    final sinStock = ProductoAdminHelpers.filtrarInventario(
      productos: productos,
      pestana: 2,
      categoriaId: 12,
      nombreCategoria: 'Carnes',
    );
    final todos = ProductoAdminHelpers.filtrarInventario(
      productos: productos,
      pestana: 0,
      categoriaId: 12,
      nombreCategoria: 'Carnes',
    );

    expect(stockBajo.map((producto) => producto['id']), [1, 2]);
    expect(sinStock.map((producto) => producto['id']), [2]);
    expect(todos.map((producto) => producto['id']), [1, 2, 4]);
  });
}
