import 'package:flutter_test/flutter_test.dart';
import 'package:nexusnote/domain/models.dart';
import 'package:nexusnote/domain/catalog/product_filter.dart';

void main() {
  const products = [
    Product(id: '1', name: 'Leche', emoji: '🥛'),
    Product(id: '2', name: 'Arroz', emoji: '🍚'),
    Product(id: '3', name: 'Café', emoji: '☕'),
    Product(id: '4', name: 'Pan', emoji: '🍞'),
  ];

  group('Filtro de productos', () {
    test('Busca productos sin distinguir mayúsculas', () {
      final result = ProductFilter.apply(products: products, query: 'ARROZ');

      expect(result.length, 1);
      expect(result.first.name, 'Arroz');
    });

    test('Busca productos sin distinguir tildes', () {
      final result = ProductFilter.apply(products: products, query: 'cafe');

      expect(result.length, 1);
      expect(result.first.name, 'Café');
    });

    test('Devuelve una lista vacía si no hay coincidencias', () {
      final result = ProductFilter.apply(
        products: products,
        query: 'Chocolate',
      );

      expect(result, isEmpty);
    });

    test('Ordena productos de forma ascendente', () {
      final result = ProductFilter.apply(
        products: products,
        order: ProductOrder.ascending,
      );

      expect(result.map((product) => product.name).toList(), [
        'Arroz',
        'Café',
        'Leche',
        'Pan',
      ]);
    });

    test('Ordena productos de forma descendente', () {
      final result = ProductFilter.apply(
        products: products,
        order: ProductOrder.descending,
      );

      expect(result.map((product) => product.name).toList(), [
        'Pan',
        'Leche',
        'Café',
        'Arroz',
      ]);
    });

    test('Una búsqueda vacía muestra todos los productos', () {
      final result = ProductFilter.apply(products: products, query: '');

      expect(result.length, 4);
    });
  });
}
