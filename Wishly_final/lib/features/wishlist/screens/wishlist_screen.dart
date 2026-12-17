import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/describe_error.dart';
import '../../../core/ui/empty_view.dart';
import '../../../core/ui/error_banner.dart';
import '../../../core/ui/list_state_view.dart';
import '../../../core/ui/routes.dart';
import '../../../core/ui/show_message.dart';
import '../models/wish.dart';
import '../state/wishlist_notifier.dart';
import '../widgets/status_chips.dart';
import '../widgets/wish_tile.dart';
import 'wish_form_args.dart';

/// Screen 4 — my collection from the CRUD backend.
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<WishlistNotifier>().load());
    });
  }

  /// R23: delete asks first with `showDialog<bool>`.
  Future<bool> _confirm(Wish wish) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Delete “${wish.title}”?'),
        content: const Text('It will be removed from the server.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Delete')),
        ],
      ),
    );
    return yes ?? false; // tapping outside the dialog = Cancel
  }

  Future<void> _delete(Wish wish) async {
    if (!await _confirm(wish) || !mounted) return;
    final notifier = context.read<WishlistNotifier>();
    try {
      await notifier.delete(wish.id);
      if (mounted) showMessage(context, 'Deleted “${wish.title}”');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, describeError(e));
    }
  }

  Future<void> _edit(Wish wish) async {
    final saved = await Navigator.pushNamed<Wish>(context, Routes.wishForm,
        arguments: WishFormArgs(wish: wish, isNew: false));
    if (saved == null || !mounted) return;
    showMessage(context, 'Saved “${saved.title}”');
  }

  Widget _item(WishlistNotifier model, Wish wish, DateTime now) => Dismissible(
        key: ValueKey(wish.id),
        direction: DismissDirection.endToStart,
        background: Container(
          color: Theme.of(context).colorScheme.errorContainer,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          child: const Icon(Icons.delete_outline),
        ),
        // Snap back at once; the row disappears only when the SERVER
        // confirms the delete (the list shows the server's answer, R23).
        confirmDismiss: (_) async {
          unawaited(_delete(wish));
          return false;
        },
        child: WishTile(
          wish: wish,
          now: now,
          deleting: model.isDeleting(wish.id),
          onEdit: () => _edit(wish),
          onDelete: () => _delete(wish),
        ),
      );

  /// Pool task 6: the empty state offers the action that fits WHY it is
  /// empty — a filter hides everything, or there is nothing yet.
  EmptyView _empty(WishlistNotifier model) =>
      model.filter != null && model.count > 0
          ? EmptyView(
              icon: Icons.filter_alt_off_outlined,
              message: 'No wishes with the status '
                  '“${StatusChips.label(model.filter)}”.',
              actionLabel: 'Show all',
              onAction: () => context.read<WishlistNotifier>().setFilter(null),
            )
          : EmptyView(
              icon: Icons.favorite_border,
              message: 'Your wishlist is empty.\n'
                  'Open a product in the catalogue and tap “Add to my wishlist”.',
              actionLabel: 'Browse the catalogue',
              onAction: () => Navigator.pop(context),
            );

  @override
  Widget build(BuildContext context) {
    final model = context.watch<WishlistNotifier>();
    final now = DateTime.now();
    final items = model.filtered(now);
    final error = model.error;
    final retry = model.loading ? null : model.load;
    return Scaffold(
      appBar: AppBar(title: Text('My wishlist (${model.count})'), actions: [
        IconButton(
          tooltip: 'Deals',
          icon: const Icon(Icons.local_offer_outlined),
          onPressed: () => Navigator.pushNamed(context, Routes.deals),
        ),
        IconButton(
          tooltip: 'Boards',
          icon: const Icon(Icons.dashboard_customize_outlined),
          onPressed: () => Navigator.pushNamed(context, Routes.boards),
        ),
      ]),
      body: Column(children: [
        StatusChips(
          selected: model.filter,
          onSelected: (s) => context.read<WishlistNotifier>().setFilter(s),
        ),
        // F9: offline with data → keep the list, say why it may be stale
        if (error != null && model.count > 0)
          ErrorBanner(error: error, onRetry: retry),
        Expanded(
          child: ListStateView(
            loading: model.loading,
            // the full-screen error only when there is nothing to show
            error: model.count == 0 ? error : null,
            isEmpty: items.isEmpty,
            onRetry: retry,
            empty: _empty(model),
            child: RefreshIndicator(
              onRefresh: model.load,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) => _item(model, items[i], now),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
