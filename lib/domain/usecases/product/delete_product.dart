import 'package:pos_app/domain/repositories/product_repository.dart';

/// Use case for deleting a product
class DeleteProduct {
  DeleteProduct(this._repository);

  final ProductRepository _repository;

  Future<void> call(String id) async {
    await _repository.deleteProduct(id);
  }
}
