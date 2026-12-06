import 'package:flutter_test/flutter_test.dart';
import 'package:nexusnote/data/api_service.dart';
import 'package:nexusnote/data/repository.dart';
import 'package:nexusnote/domain/models.dart';
import 'package:nexusnote/presentation/view_models.dart';

class FakeNexusRepository extends NexusRepository {
  FakeNexusRepository()
    : super(ApiService(url: 'https://example.invalid', anonKey: 'test-key'));

  bool shouldFail = false;

  final List<Product> fakeProducts = [
    const Product(id: '1', name: 'Arroz'),
    const Product(id: '2', name: 'Leche'),
  ];

  final List<ShoppingList> fakeLists = [
    const ShoppingList(id: '1', name: 'Compras del hogar'),
  ];

  @override
  Future<List<Product>> products() async {
    if (shouldFail) {
      throw Exception('Error simulado de conexión');
    }

    return List<Product>.of(fakeProducts);
  }

  @override
  Future<List<ShoppingList>> lists() async {
    return List<ShoppingList>.of(fakeLists);
  }

   @override
  Future<void> createList(String name, {String icon = '🛒'}) async {
    fakeLists.add(
      ShoppingList(id: '${fakeLists.length + 1}', name: name, icon: icon),
    );
  }
}

void main() {
  late FakeNexusRepository repository;
  late CatalogViewModel viewModel;

  setUp(() {
    repository = FakeNexusRepository();
    viewModel = CatalogViewModel(repository);
  });

  tearDown(() {
    viewModel.dispose();
    repository.api.dio.close();
  });

  group('CatalogViewModel', () {
    test('Carga correctamente productos y listas', () async {
      await viewModel.load();

      expect(viewModel.products.length, 2);
      expect(viewModel.lists.length, 1);
      expect(viewModel.loading, isFalse);
      expect(viewModel.error, isNull);
    });

    test('Gestiona un error y permite reintentar', () async {
      repository.shouldFail = true;

      await viewModel.load();

      expect(viewModel.error, isNotNull);
      expect(viewModel.loading, isFalse);
      expect(viewModel.products, isEmpty);

      repository.shouldFail = false;

      await viewModel.load();

      expect(viewModel.error, isNull);
      expect(viewModel.products.length, 2);
    });

    test('Crea una lista y actualiza el catálogo', () async {
      await viewModel.load();
      await viewModel.createList('Compras del mes');

      expect(viewModel.lists.length, 2);
      expect(viewModel.lists.last.name, 'Compras del mes');
      expect(viewModel.saving, isFalse);
      expect(viewModel.error, isNull);
    });
  });
}
