import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/env.dart';
import '../../../core/ui/error_view.dart';
import '../../../core/ui/open_link.dart';
import '../../../core/ui/routes.dart';
import '../../../core/ui/show_message.dart';
import '../../compare/models/comparison.dart';
import '../../compare/state/compare_notifier.dart';
import '../../wishlist/models/wish.dart';
import '../../wishlist/screens/wish_form_args.dart';
import '../../wishlist/state/wishlist_notifier.dart';
import '../models/product.dart';
import '../state/catalogue_notifier.dart';
import '../widgets/price_text.dart';
import '../widgets/product_facts.dart';
import '../widgets/product_thumb.dart';
import '../widgets/review_tile.dart';

/// Screen 3 — everything about one product, "Add to my wishlist".
///
/// R12: opens at once with the product from the list, then refreshes it
/// from GET /products/{id}. If the user pops while that request is in
/// flight, the answer is IGNORED (`if (!mounted) return`) — no setState
/// after dispose, the console stays clean.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Product _product = widget.product;
  bool _refreshing = true;

  /// F10: the server says 404 — the product was removed from the catalogue.
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final catalogue = context.read<CatalogueNotifier>();
    try {
      final fresh = await catalogue.fetchProduct(_product.id);
      if (!mounted) {
        log('detail closed mid-flight → answer ignored', name: 'api');
        return;
      }
      setState(() => _product = fresh);
    } on NotFoundException {
      if (mounted) setState(() => _gone = true);
    } on ApiException catch (e) {
      // Not fatal: we still show the copy from the list.
      log('detail refresh failed: $e', name: 'catalogue');
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _addToWishlist() async {
    final saved = await Navigator.pushNamed<Wish>(
      context,
      Routes.wishForm,
      arguments: WishFormArgs(
        isNew: true,
        wish: Wish.draft(
          productId: _product.id,
          title: _product.title,
          price: _product.finalPrice,
          thumbnail: _product.thumbnail,
          now: DateTime.now(),
        ),
      ),
    );
    // R25: the caller checks null (user backed out) and mounted.
    if (saved == null || !mounted) return;
    showMessage(context, 'Added “${saved.title}” to your wishlist');
  }

  /// Adds to / removes from the comparison; full → say why.
  Future<void> _toggleCompare() async {
    final added = await context.read<CompareNotifier>().toggle(_product);
    if (!added && mounted) {
      showMessage(context,
          'You can compare up to ${Comparison.max} products. Remove one first.');
    }
  }

  /// Defence task 11: a URL built from the id with Uri(scheme:, host:, path:).
  Uri get _webUri => Uri(
      scheme: 'https',
      host: Env.catalogueHost,
      path: '/products/${_product.id}');

  /// Everything about one product: picture, price, nested facts, reviews.
  Widget _details(Product p) =>
      ListView(padding: const EdgeInsets.only(bottom: 96), children: [
        Center(child: ProductThumb(url: p.thumbnail, size: 220)),
        Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text('★ ${p.rating.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            PriceText(product: p, large: true),
            const SizedBox(height: 12),
            Text(p.description),
          ]),
        ),
        ProductFacts(product: p),
        ListTile(
          leading: const Icon(Icons.open_in_browser),
          title: const Text('Open on dummyjson.com'),
          subtitle: Text(_webUri.toString()),
          onTap: () => openLink(context, _webUri),
        ),
        const Divider(),
        ListTile(title: Text('Reviews (${p.reviews.length})')),
        for (final r in p.reviews) ReviewTile(review: r),
      ]);

  @override
  Widget build(BuildContext context) {
    final p = _product;
    // select: rebuild only when "is it in my wishlist" flips.
    final inWishlist =
        context.select<WishlistNotifier, bool>((w) => w.containsProduct(p.id));
    final inCompare =
        context.select<CompareNotifier, bool>((c) => c.contains(p.id));
    if (_gone) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView.forError(const NotFoundException()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(p.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: inCompare ? 'Remove from compare' : 'Add to compare',
            isSelected: inCompare,
            icon: const Icon(Icons.compare_arrows),
            selectedIcon: const Icon(Icons.check_circle_outline),
            onPressed: _toggleCompare,
          ),
        ],
        bottom: _refreshing
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2))
            : null,
      ),
      body: _details(p),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: inWishlist ? null : _addToWishlist,
        icon: Icon(inWishlist ? Icons.favorite : Icons.favorite_border),
        label: Text(inWishlist ? 'In your wishlist' : 'Add to my wishlist'),
      ),
    );
  }
}
