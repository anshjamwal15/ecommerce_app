/// Constants for repository collections
class RepositoryConstants {
  RepositoryConstants._();

  /// Collection prefix for all ecommerce app collections
  /// Using a document ID 'data' to create a valid subcollection path
  static const String collectionPrefix = 'ecommerce_app/data';

  /// Helper method to get prefixed collection path
  /// Returns: 'ecommerce_app/data/{collectionName}'
  static String collection(String name) => '$collectionPrefix/$name';
}
