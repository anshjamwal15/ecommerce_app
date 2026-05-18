import 'package:flutter_test/flutter_test.dart';

import 'package:ecommerce_app/data/models/product_model.dart';

void main() {
  group('ProductModel.fromFakeStoreJson', () {
    test('maps Fake Store fields including nested rating', () {
      final product = ProductModel.fromFakeStoreJson({
        'id': 1,
        'title': 'Fjallraven backpack',
        'price': 109.95,
        'description': 'Your perfect pack for daily use',
        'category': "men's clothing",
        'image': 'https://fakestoreapi.com/img.jpg',
        'rating': {'rate': 3.9, 'count': 120},
      });

      expect(product.id, '1');
      expect(product.name, 'Fjallraven backpack');
      expect(product.price, 109.95);
      expect(product.description, contains('perfect pack'));
      expect(product.categoryId, "men's clothing");
      expect(product.images, ['https://fakestoreapi.com/img.jpg']);
      expect(product.rating, 3.9);
      expect(product.reviewCount, 120);
    });

    test('humanizes multi-word categories', () {
      final product = ProductModel.fromFakeStoreJson({
        'id': 2,
        'title': 'T',
        'price': 10.0,
        'description': '',
        'category': "women's clothing",
        'image': '',
        'rating': {'rate': 0, 'count': 0},
      });
      expect(product.category, "Women's Clothing");
    });
  });
}
