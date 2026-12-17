import '../models/dimensions.dart';
import '../models/product.dart';
import '../models/review.dart';

/// Deterministic data for USE_FAKES=true and for tests. No network, no images
/// from the internet needed (thumbnail '' → the tile draws a placeholder).
final fakeProducts = <Product>[
  Product(
    id: 1,
    title: 'iPhone 9',
    description: 'An apple mobile which is nothing like apple.',
    category: 'smartphones',
    price: 549,
    discountPercentage: 12.96,
    rating: 4.69,
    stock: 94,
    thumbnail: '',
    brand: 'Apple',
    availability: 'In Stock',
    warranty: '1 year warranty',
    shipping: 'Ships in 1 week',
    tags: const ['smartphones', 'apple'],
    dimensions: const Dimensions(width: 7.1, height: 14.7, depth: 0.8),
    reviews: [
      Review(
        rating: 5,
        comment: 'Very happy with my purchase!',
        date: DateTime.utc(2025, 4, 30),
        reviewerName: 'Eleanor Collins',
        reviewerEmail: 'eleanor.collins@x.dummyjson.com',
      ),
    ],
  ),
  const Product(
    id: 2,
    title: 'MacBook Pro 14',
    description: 'A powerful laptop for work and study.',
    category: 'laptops',
    price: 1999.99,
    discountPercentage: 9.3,
    rating: 4.57,
    stock: 24,
    thumbnail: '',
    brand: 'Apple',
    availability: 'In Stock',
    dimensions: Dimensions(width: 31.3, height: 22.1, depth: 1.6),
  ),
  Product(
    id: 3,
    title: 'Essence Mascara Lash Princess',
    description: 'A popular mascara known for its volumizing effects.',
    category: 'beauty',
    price: 9.99,
    discountPercentage: 7.17,
    rating: 4.94,
    stock: 5,
    thumbnail: '',
    brand: 'Essence',
    availability: 'Low Stock',
    dimensions: const Dimensions(width: 23.17, height: 14.43, depth: 28.01),
    reviews: [
      Review(
        rating: 2,
        comment: 'Would not recommend!',
        date: DateTime.utc(2025, 5, 2),
        reviewerName: 'Lucas Gordon',
        reviewerEmail: 'lucas.gordon@x.dummyjson.com',
      ),
    ],
  ),
  const Product(
    id: 4,
    title: 'Calvin Klein CK One',
    description: 'A classic unisex fragrance.',
    category: 'fragrances',
    price: 49.99,
    discountPercentage: 0.32,
    rating: 4.37,
    stock: 29,
    thumbnail: '',
    dimensions: Dimensions(width: 29.36, height: 27.76, depth: 20.72),
  ),
  const Product(
    id: 5,
    title: 'Annibale Colombo Sofa',
    description: 'A comfortable three-seat sofa.',
    category: 'furniture',
    price: 2499.99,
    discountPercentage: 14.4,
    rating: 3.08,
    stock: 0,
    thumbnail: '',
    brand: 'Annibale Colombo',
    availability: 'Out of Stock',
    dimensions: Dimensions(width: 200, height: 85, depth: 90),
  ),
  const Product(
    id: 6,
    title: "Black Women's Gown",
    description: 'An elegant evening gown.',
    category: 'womens-dresses',
    price: 129.99,
    discountPercentage: 5,
    rating: 4.1,
    stock: 18,
    thumbnail: '',
    dimensions: Dimensions(width: 40, height: 140, depth: 2),
  ),
];

/// F4 / F11: the six products above plus deterministic filler items, so the
/// infinite scroll can be shown offline with USE_FAKES=true (3 pages of 20).
final fakeCatalogue = <Product>[
  ...fakeProducts,
  for (var id = 7; id <= 50; id++)
    Product(
      id: id,
      title: 'Sample item $id',
      description: 'A deterministic filler product for the offline demo.',
      category: 'mobile-accessories',
      price: 5.0 + id,
      discountPercentage: id % 3 == 0 ? 10 : 0,
      rating: 3 + (id % 20) / 10,
      stock: id % 7,
      thumbnail: '',
      dimensions: const Dimensions(width: 10, height: 10, depth: 2),
    ),
];
