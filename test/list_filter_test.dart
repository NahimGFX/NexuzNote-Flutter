import 'package:flutter_test/flutter_test.dart';
import 'package:nexusnote/domain/models.dart';
import 'package:nexusnote/domain/catalog/list_filter.dart';

void main() {
  const lists = [
    ShoppingList(id: '1', name: 'Compras del hogar'),
    ShoppingList(id: '2', name: 'Compras de la semana'),
    ShoppingList(id: '3', name: 'Artículos de limpieza'),
  ];

  group('Filtro de listas', () {
    test('Encuentra una lista por su nombre', () {
      final result = ListFilter.apply(lists: lists, query: 'hogar');

      expect(result.length, 1);
      expect(result.first.id, '1');
    });

    test('Busca listas sin distinguir mayúsculas ni tildes', () {
      final result = ListFilter.apply(lists: lists, query: 'ARTICULOS');

      expect(result.length, 1);
      expect(result.first.id, '3');
    });

    test('Devuelve una lista vacía cuando no hay resultados', () {
      final result = ListFilter.apply(lists: lists, query: 'Vacaciones');

      expect(result, isEmpty);
    });
  });
}
