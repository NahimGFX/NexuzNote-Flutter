import '../models.dart';
import 'product_filter.dart';

class ListFilter {
  static List<ShoppingList> apply({
    required List<ShoppingList> lists,
    String query = '',
  }) {
    final normalizedQuery = ProductFilter.normalize(query);

    return lists.where((list) {
      return ProductFilter.normalize(list.name).contains(normalizedQuery);
    }).toList();
  }
}
