import 'package:pos_app/domain/entities/product_entity.dart';
import 'package:pos_app/domain/repositories/product_repository.dart';

/// Use case for getting all products
class GetProducts {
  GetProducts(this._repository);

  final ProductRepository _repository;

  Future<List<ProductEntity>> call({
    int? limit,
    int? offset,
    bool activeOnly = true,
  }) async {
    return _repository.getProducts(
      limit: limit,
      offset: offset,
      activeOnly: activeOnly,
    );
  }
}
