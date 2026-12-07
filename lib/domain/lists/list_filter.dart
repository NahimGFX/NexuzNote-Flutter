import '../models.dart';

class ListFilter {
  static List<ShoppingList> apply({
    required List<ShoppingList> lists,
    String query = '',
  }) {
    final normalizedQuery = _normalize(query);

    return lists.where((list) {
      return _normalize(list.name).contains(normalizedQuery);
    }).toList();
  }

  static String _normalize(String value) {
    const replacements = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
    };

    var result = value.trim().toLowerCase();
    replacements.forEach((original, replacement) {
      result = result.replaceAll(original, replacement);
    });
    return result;
  }
}
