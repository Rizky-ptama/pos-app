import 'package:pos_app/domain/entities/product_entity.dart';
import 'package:pos_app/domain/repositories/product_repository.dart';
import 'package:uuid/uuid.dart';

/// Use case for adding a new product
class AddProduct {
  AddProduct(this._repository);

  final ProductRepository _repository;

  Future<ProductEntity> call({
    required String name,
    required double price,
    required int stock,
    String? category,
    String? imagePath,
    String? description,
  }) async {
    final now = DateTime.now();
    final product = ProductEntity(
      id: const Uuid().v4(),
      name: name.trim(),
      price: price,
      stock: stock,
      category: category,
      imagePath: imagePath,
      description: description?.trim(),
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );

    await _repository.addProduct(product);
    return product;
  }
}
