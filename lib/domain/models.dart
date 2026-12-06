class Product {
  const Product({
    required this.id,
    required this.name,
    this.emoji = '🛒',
    this.imageUrl,
  });

  final String id;
  final String name;
  final String emoji;
  final String? imageUrl;
  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: '${json['id']}',
    name: '${json['name']}',
    emoji: '${json['emoji'] ?? '🛒'}',
    imageUrl: json['image_url'] as String?,
  );
}

class ShoppingList {
  const ShoppingList({
    required this.id,
    required this.name,
    this.icon = '🛒',
  });

  final String id;
  final String name;
  final String icon;
  factory ShoppingList.fromJson(Map<String, dynamic> json) => ShoppingList(
    id: '${json['id']}',
    name: '${json['name']}',
    icon: '${json['icon'] ?? '🛒'}',
  );
}

class ListItem {
  const ListItem({
    required this.id,
    required this.listId,
    required this.productId,
    required this.quantity,
    required this.purchased,
    this.productName = 'Producto',
  });
  final String id, listId, productId, productName;
  final int quantity;
  final bool purchased;
  factory ListItem.fromJson(Map<String, dynamic> json) => ListItem(
    id: '${json['id']}',
    listId: '${json['list_id']}',
    productId: '${json['product_id']}',
    quantity: (json['quantity'] as num? ?? 1).toInt(),
    purchased: json['is_purchased'] == true,
    productName: '${(json['products'] as Map?)?['name'] ?? 'Producto'}',
  );
}
