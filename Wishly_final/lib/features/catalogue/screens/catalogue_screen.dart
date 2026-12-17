import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/empty_view.dart';
import '../../../core/ui/list_state_view.dart';
import '../../../core/ui/routes.dart';
import '../../../core/ui/stale_banner.dart';
import '../../compare/widgets/compare_button.dart';
import '../../wishlist/state/wishlist_notifier.dart';
import '../../wishlist/widgets/wishlist_badge_button.dart';
import '../models/product.dart';
import '../state/catalogue_notifier.dart';
import '../widgets/category_chips.dart';
import '../widgets/page_footer.dart';
import '../widgets/product_grid.dart';
import '../widgets/search_field.dart';

/// Screen 2 — the catalogue (home after sign-in).
class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  static const _debounce = Duration(milliseconds: 500);

  final _search = TextEditingController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // After the first frame: load() calls notifyListeners() at once, and
    // notifying while the tree is still being built is not allowed.
    // read (not watch) — this is not build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final catalogue = context.read<CatalogueNotifier>();
      if (catalogue.items.isEmpty) unawaited(catalogue.load());
      unawaited(context.read<WishlistNotifier>().load());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// R22: one request 500 ms after the user stops typing, not one per letter.
  void _onChanged(String text) {
    _timer?.cancel();
    _timer = Timer(_debounce, () => _submit(text));
  }

  void _submit(String text) {
    _timer?.cancel();
    unawaited(context.read<CatalogueNotifier>().search(text));
  }

  void _clear() {
    _search.clear();
    _submit('');
  }

  void _open(Product product) =>
      Navigator.pushNamed(context, Routes.product, arguments: product);

  /// The four states of the catalogue (R21) and the list itself.
  Widget _list(CatalogueNotifier model, VoidCallback? retry) => ListStateView(
        loading: model.loading,
        error: model.error,
        isEmpty: model.items.isEmpty,
        onRetry: retry,
        empty: EmptyView(
          icon: Icons.search_off,
          message: model.query.isEmpty
              ? 'No products in this category yet.'
              : 'Nothing found for “${model.query}”.',
          actionLabel: 'Show all products',
          onAction: () {
            _search.clear();
            unawaited(context.read<CatalogueNotifier>().setCategory(null));
          },
        ),
        child: RefreshIndicator(
          onRefresh: model.load,
          child: ProductGrid(
            items: model.items,
            onOpen: _open,
            // F4: near the end → the next page (the notifier ignores
            // repeated calls while one is in flight)
            onEndReached: () =>
                unawaited(context.read<CatalogueNotifier>().loadMore()),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueNotifier>();
    final retry = model.loading ? null : model.load;
    return Scaffold(
      appBar: AppBar(title: const Text('Wishly'), actions: [
        const CompareButton(),
        const WishlistBadgeButton(),
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.pushNamed(context, Routes.settings),
        ),
      ]),
      body: Column(children: [
        SearchField(
          controller: _search,
          onChanged: _onChanged,
          onSubmitted: _submit,
          onClear: _clear,
        ),
        CategoryChips(
          selected: model.query.isEmpty ? model.category : null,
          onSelected: (slug) {
            _search.clear();
            unawaited(context.read<CatalogueNotifier>().setCategory(slug));
          },
        ),
        if (model.fromCache)
          StaleBanner(savedAt: model.savedAt, onRetry: retry),
        Expanded(child: _list(model, retry)),
        PageFooter(
          loading: model.loadingMore,
          error: model.moreError,
          onRetry: () =>
              unawaited(context.read<CatalogueNotifier>().loadMore()),
        ),
      ]),
    );
  }
}
