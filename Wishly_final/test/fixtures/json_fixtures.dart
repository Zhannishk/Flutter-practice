import 'dart:convert';

/// A product exactly in dummyjson's shape (trimmed). A NEW map every call,
/// so a test can break one field without affecting the others.
Map<String, dynamic> productJson({int id = 1}) => {
      'id': id,
      'title': 'Essence Mascara Lash Princess',
      'description': 'A popular mascara.',
      'category': 'beauty',
      'price': 9.99,
      'discountPercentage': 7.17,
      'rating': 4.94,
      'stock': 5,
      'tags': ['beauty', 'mascara'],
      'brand': 'Essence',
      'weight': 2,
      'dimensions': {'width': 23.17, 'height': 14.43, 'depth': 28.01},
      'warrantyInformation': '1 month warranty',
      'shippingInformation': 'Ships in 1 month',
      'availabilityStatus': 'Low Stock',
      'reviews': [
        {
          'rating': 2,
          'comment': 'Very unhappy with my purchase!',
          'date': '2025-04-30T09:41:02.053Z',
          'reviewerName': 'John Doe',
          'reviewerEmail': 'john.doe@x.dummyjson.com',
        },
      ],
      'images': ['https://cdn.dummyjson.com/p/1.webp'],
      'thumbnail': 'https://cdn.dummyjson.com/p/thumbnail.webp',
    };

/// The body of GET /products/search?q=…
String searchBody(List<Map<String, dynamic>> products) => jsonEncode({
      'products': products,
      'total': products.length,
      'skip': 0,
      'limit': 30,
    });

/// A wish exactly as MockAPI returns it (id is a String).
Map<String, dynamic> wishJson({String id = '1', int productId = 1}) => {
      'id': id,
      'productId': productId,
      'title': 'Essence Mascara',
      'price': 9.27,
      'targetPrice': 8,
      'priority': 'high',
      'deadline': '2027-01-10T00:00:00.000',
      'bought': false,
      'note': 'gift for Zhaniya',
      'thumbnail': null,
    };
