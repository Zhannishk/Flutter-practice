/// dummyjson.com category slugs the app offers as filter chips.
/// (The full list is GET /products/category-list.)
abstract final class Categories {
  static const all = <String>[
    'smartphones',
    'laptops',
    'tablets',
    'mobile-accessories',
    'beauty',
    'fragrances',
    'skin-care',
    'womens-dresses',
    'womens-bags',
    'womens-jewellery',
    'mens-shirts',
    'mens-watches',
    'sunglasses',
    'furniture',
    'home-decoration',
    'groceries',
    'sports-accessories',
  ];

  /// 'womens-dresses' → 'Womens dresses'
  static String label(String slug) {
    final words = slug.replaceAll('-', ' ');
    return words.isEmpty ? words : words[0].toUpperCase() + words.substring(1);
  }
}
