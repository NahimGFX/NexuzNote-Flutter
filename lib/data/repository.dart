import 'dart:typed_data';

import 'api_service.dart';
import '../domain/models.dart';

/// Repository boundary keeps screens and ViewModels independent from HTTP.
class NexusRepository {
  NexusRepository(this.api);
  final ApiService api;
  Future<void> signIn(String email, String password) async {
    await api.authenticate(
      'token?grant_type=password',
      email,
      password,
    );
  }

  Future<void> signUp(String email, String password) async {
    await api.authenticate('signup', email, password);
  }

  Future<void> signOut() => api.signOut();
  Future<List<Product>> products() async => (await api.select(
    'products',
    query: 'select=id,name,emoji,image_url&order=name',
  )).map((e) => Product.fromJson(Map<String, dynamic>.from(e))).toList();
  Future<List<ShoppingList>> lists() async => (await api.select(
    'shopping_lists',
    query: 'select=id,name,icon&order=created_at.desc',
  )).map((e) => ShoppingList.fromJson(Map<String, dynamic>.from(e))).toList();
  Future<List<ListItem>> items(String listId) async => (await api.select(
    'shopping_list_items',
    query:
        'select=id,list_id,product_id,quantity,is_purchased,products(name)&list_id=eq.$listId&order=id.desc',
  )).map((e) => ListItem.fromJson(Map<String, dynamic>.from(e))).toList();

  Future<void> createList(String name, {String icon = '🛒'}) {
    return api.insert('shopping_lists', {'name': name, 'icon': icon});
  }

  Future<void> addItem(
    String listId,
    String productId,
    int quantity,
  ) =>

      api.insert('shopping_list_items', {
        'list_id': listId,
        'product_id': productId,
        'quantity': quantity,
        'is_purchased': false,
      });
  Future<void> markPurchased(String id, bool value) =>
      api.patch('shopping_list_items', id, {'is_purchased': value});

  // Actualizar la cantidad de un producto.
  Future<void> updateItemQuantity(String id, int quantity) =>
      api.patch(
        'shopping_list_items',
        id,
        {'quantity': quantity},
      );

  // Eliminar un producto de una lista.
  Future<void> deleteItem(String id) =>
      api.delete('shopping_list_items', id);

  // Crear producto, guardar fotografía y agregarlo a una lista.
  Future<void> createProductAndAddToList({
    required String listId,
    required String name,
    required String category,
    required int quantity,
    Uint8List? imageBytes,
    String? imageFileName,
    String? imageContentType,
  }) async {
    String? imageUrl;

    // 1. Subir la fotografía si se seleccionó una.
    if (imageBytes != null) {
      if (imageFileName == null || imageContentType == null) {
        throw Exception('Faltan los datos de la fotografía.');
      }

      final extension = imageFileName.contains('.')
          ? imageFileName.split('.').last.toLowerCase()
          : 'jpg';

      final uniqueFileName =
          'product_${DateTime.now().microsecondsSinceEpoch}.$extension';

      imageUrl = await api.uploadProductImage(
        fileName: uniqueFileName,
        bytes: imageBytes,
        contentType: imageContentType,
      );
    }

    // 2. Buscar si el producto ya existe.
    final existingProducts = await api.select(
      'products',
      query:
          'select=id,image_url&name=eq.${Uri.encodeQueryComponent(name)}',
    );

    String productId;

    // 3. Si existe, reutilizar su ID.
    if (existingProducts.isNotEmpty) {
      final existingProduct = existingProducts.first;
      productId = '${existingProduct['id']}';

      // Actualizar la fotografía del producto existente.
      if (imageUrl != null) {
        await api.patch(
          'products',
          productId,
          {'image_url': imageUrl},
        );
      }
    } else {
      // 4. Si no existe, crearlo en Supabase.
      final createdProduct = await api.insertReturning(
        'products',
        {
          'name': name,
          'category': category,
          'emoji': '🛒',
          if (imageUrl != null) 'image_url': imageUrl,
        },
      );

      productId = '${createdProduct['id']}';
    }

    // 5. Comprobar si ya está en la lista seleccionada.
    final existingItems = await api.select(
      'shopping_list_items',
      query:
          'select=id,quantity&list_id=eq.$listId&product_id=eq.$productId',
    );

    if (existingItems.isNotEmpty) {
      // 6. Si ya está, acumular la cantidad.
      final item = existingItems.first;
      final itemId = '${item['id']}';
      final oldQuantity = (item['quantity'] as num).toInt();

      await api.patch(
        'shopping_list_items',
        itemId,
        {'quantity': oldQuantity + quantity},
      );
    } else {
      // 7. Si no está, agregarlo a la lista.
      await api.insert(
        'shopping_list_items',
        {
          'list_id': listId,
          'product_id': productId,
          'quantity': quantity,
          'is_purchased': false,
        },
      );
    }
  }
}
