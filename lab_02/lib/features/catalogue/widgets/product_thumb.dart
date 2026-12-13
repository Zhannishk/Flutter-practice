import 'package:flutter/material.dart';

/// A product picture; a placeholder when there is no URL (fakes, tests)
/// or when the download fails (offline).
class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, required this.url, this.size = 56});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: size,
      height: size,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(Icons.shopping_bag_outlined, size: size * 0.45),
    );
    if (url.isEmpty) return placeholder;
    return Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }
}
