import '../models.dart';

enum ProductOrder { ascending, descending }

class ProductFilter {
  static String normalize(String value) {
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

  static List<Product> apply({
    required List<Product> products,
    String query = '',
    ProductOrder order = ProductOrder.ascending,
  }) {
    final normalizedQuery = normalize(query);

    final result = products.where((product) {
      return normalize(product.name).contains(normalizedQuery);
    }).toList();

    result.sort((a, b) {
      final comparison = normalize(a.name).compareTo(normalize(b.name));

      return order == ProductOrder.ascending ? comparison : -comparison;
    });

    return result;
  }
}
