import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/empty_view.dart';
import '../../../core/ui/error_view.dart';
import '../../../core/ui/routes.dart';
import '../../catalogue/widgets/product_thumb.dart';
import '../../wishlist/models/wish.dart';
import '../../wishlist/screens/wish_form_args.dart';
import '../../wishlist/state/wishlist_notifier.dart';
import '../models/board.dart';
import '../state/boards_notifier.dart';

/// One board and the wishes filed under it.
class BoardDetailScreen extends StatelessWidget {
  const BoardDetailScreen({super.key, required this.board});

  /// The board as it was when the screen opened; the live copy comes
  /// from BoardsNotifier (it may have been renamed or deleted).
  final Board board;

  @override
  Widget build(BuildContext context) {
    final live =
        context.select<BoardsNotifier, Board?>((b) => b.byId(board.id));
    if (live == null) {
      // F10: deleted meanwhile → "It's gone" + Go back
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView.forError(const NotFoundException()),
      );
    }
    final now = DateTime.now();
    final wishes = [
      for (final w in context.watch<WishlistNotifier>().visible)
        if (w.boardId == live.id) w,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(live.label)),
      body: wishes.isEmpty
          ? const EmptyView(
              icon: Icons.inbox_outlined,
              message: 'No wishes on this board yet.\n'
                  'Open a wish and choose this board in its form.',
            )
          : ListView(children: [
              for (final w in wishes)
                ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ProductThumb(url: w.thumbnail ?? '', size: 48),
                  ),
                  title: Text(w.title),
                  subtitle: Text(w.statusLabel(now)),
                  trailing: Text('\$${w.price.toStringAsFixed(2)}'),
                  onTap: () => Navigator.pushNamed<Wish>(
                      context, Routes.wishForm,
                      arguments: WishFormArgs(wish: w, isNew: false)),
                ),
            ]),
    );
  }
}
