import 'package:pos_app/domain/entities/product_entity.dart';
import 'package:pos_app/domain/repositories/product_repository.dart';

/// Use case for updating an existing product
class UpdateProduct {
  UpdateProduct(this._repository);

  final ProductRepository _repository;

  Future<ProductEntity> call(ProductEntity product) async {
    final updatedProduct = product.copyWith(
      updatedAt: DateTime.now(),
    );

    await _repository.updateProduct(updatedProduct);
    return updatedProduct;
  }
}
