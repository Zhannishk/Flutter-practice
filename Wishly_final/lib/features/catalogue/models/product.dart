import 'package:flutter/foundation.dart';

import '../../../core/json_read.dart';
import 'dimensions.dart';
import 'review.dart';

/// A catalogue item from dummyjson.com/products (read-only).
/// R13: immutable — every field final, const constructor, copyWith.
@immutable
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    required this.dimensions,
    this.brand,
    this.availability,
    this.warranty,
    this.shipping,
    this.images = const [],
    this.tags = const [],
    this.reviews = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json.read<num>('id').toInt(),
        title: json.read<String>('title'),
        description: json.read<String>('description'),
        category: json.read<String>('category'),
        price: json.read<num>('price').toDouble(),
        discountPercentage: json.read<num>('discountPercentage').toDouble(),
        rating: json.read<num>('rating').toDouble(),
        stock: json.read<num>('stock').toInt(),
        thumbnail: json.read<String>('thumbnail'),
        // the nested object, parsed by its own fromJson
        dimensions:
            Dimensions.fromJson(json.read<Map<String, dynamic>>('dimensions')),
        // some products have no brand → String?
        brand: json.read<String?>('brand'),
        availability: json.read<String?>('availabilityStatus'),
        warranty: json.read<String?>('warrantyInformation'),
        shipping: json.read<String?>('shippingInformation'),
        images: [
          for (final url in json.read<List<dynamic>?>('images') ?? const [])
            url as String,
        ],
        tags: [
          for (final tag in json.read<List<dynamic>?>('tags') ?? const [])
            tag as String,
        ],
        reviews: [
          for (final r in json.read<List<dynamic>?>('reviews') ?? const [])
            Review.fromJson(r as Map<String, dynamic>),
        ],
      );

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String thumbnail;
  final Dimensions dimensions;
  final String? brand;
  final String? availability;
  final String? warranty;
  final String? shipping;
  final List<String> images;
  final List<String> tags;
  final List<Review> reviews;

  // ---- R16: derived values live here, never in build() ----

  /// The price after the discount, rounded to cents.
  double get finalPrice =>
      (price * (1 - discountPercentage / 100) * 100).roundToDouble() / 100;

  bool get inStock => stock > 0;

  bool get hasDiscount => discountPercentage >= 1;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'price': price,
        'discountPercentage': discountPercentage,
        'rating': rating,
        'stock': stock,
        'thumbnail': thumbnail,
        'dimensions': dimensions.toJson(),
        'brand': brand,
        'availabilityStatus': availability,
        'warrantyInformation': warranty,
        'shippingInformation': shipping,
        'images': images,
        'tags': tags,
        'reviews': [for (final r in reviews) r.toJson()],
      };

  Product copyWith({
    String? title,
    double? price,
    double? discountPercentage,
    int? stock,
    List<Review>? reviews,
  }) =>
      Product(
        id: id,
        title: title ?? this.title,
        description: description,
        category: category,
        price: price ?? this.price,
        discountPercentage: discountPercentage ?? this.discountPercentage,
        rating: rating,
        stock: stock ?? this.stock,
        thumbnail: thumbnail,
        dimensions: dimensions,
        brand: brand,
        availability: availability,
        warranty: warranty,
        shipping: shipping,
        images: images,
        tags: tags,
        reviews: reviews ?? this.reviews,
      );

  @override
  bool operator ==(Object other) =>
      other is Product &&
      other.id == id &&
      other.title == title &&
      other.price == price &&
      other.discountPercentage == discountPercentage &&
      other.stock == stock &&
      other.dimensions == dimensions &&
      listEquals(other.reviews, reviews);

  @override
  int get hashCode =>
      Object.hash(id, title, price, discountPercentage, stock, dimensions);
}
