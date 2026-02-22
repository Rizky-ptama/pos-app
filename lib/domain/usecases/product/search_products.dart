import 'package:pos_app/domain/entities/product_entity.dart';
import 'package:pos_app/domain/repositories/product_repository.dart';

/// Use case for searching products
class SearchProducts {
  SearchProducts(this._repository);

  final ProductRepository _repository;

  Future<List<ProductEntity>> call(String query) async {
    return _repository.searchProducts(query);
  }
}
