import 'dart:convert';

import 'package:http/http.dart' as http;

/// HTTP client for [Fake Store API](https://fakestoreapi.com/docs).
class FakeStoreProductRemoteDatasource {
  FakeStoreProductRemoteDatasource({http.Client? client})
      : _client = client ?? http.Client();

  static const _baseUri = 'https://fakestoreapi.com';

  final http.Client _client;

  Uri _uri(String path) => Uri.parse('$_baseUri$path');

  /// Category names may contain apostrophes and spaces (e.g. `men's clothing`).
  Uri _categoryUri(String category) =>
      Uri.https('fakestoreapi.com', '/products/category/${Uri.encodeComponent(category)}');

  Future<List<Map<String, dynamic>>> fetchProducts() async {
    final response = await _client.get(_uri('/products'));
    _throwIfFailed(response);
    final list = json.decode(response.body) as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> fetchProductById(String id) async {
    final response = await _client.get(_uri('/products/$id'));
    _throwIfFailed(response);
    return json.decode(response.body) as Map<String, dynamic>;
  }

  Future<List<String>> fetchCategories() async {
    final response = await _client.get(_uri('/products/categories'));
    _throwIfFailed(response);
    final list = json.decode(response.body) as List<dynamic>;
    return list.map((e) => e.toString()).toList();
  }

  Future<List<Map<String, dynamic>>> fetchProductsInCategory(String category) async {
    final response = await _client.get(_categoryUri(category.trim()));
    _throwIfFailed(response);
    final list = json.decode(response.body) as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  }

  void _throwIfFailed(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'FakeStore request failed (${response.statusCode}): ${response.body}',
      );
    }
  }
}
