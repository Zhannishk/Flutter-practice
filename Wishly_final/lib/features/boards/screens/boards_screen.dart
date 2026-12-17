import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/describe_error.dart';
import '../../../core/ui/empty_view.dart';
import '../../../core/ui/list_state_view.dart';
import '../../../core/ui/routes.dart';
import '../../../core/ui/show_message.dart';
import '../../wishlist/state/wishlist_notifier.dart';
import '../models/board.dart';
import '../state/boards_notifier.dart';
import '../widgets/board_form_dialog.dart';
import '../widgets/board_tile.dart';

/// My boards — the second CRUD collection (MockAPI resource `boards`).
class BoardsScreen extends StatefulWidget {
  const BoardsScreen({super.key});

  @override
  State<BoardsScreen> createState() => _BoardsScreenState();
}

class _BoardsScreenState extends State<BoardsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<BoardsNotifier>().load());
    });
  }

  Future<void> _edit([Board? board]) async {
    final saved = await showDialog<Board>(
      context: context,
      builder: (_) => BoardFormDialog(board: board),
    );
    if (saved == null || !mounted) return;
    showMessage(context, 'Saved “${saved.name}”');
  }

  /// F7: delete asks first.
  Future<void> _delete(Board board) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Delete “${board.name}”?'),
        content: const Text('The wishes stay in your wishlist.'),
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
    if (!(yes ?? false) || !mounted) return;
    final notifier = context.read<BoardsNotifier>();
    try {
      await notifier.delete(board.id);
      if (mounted) showMessage(context, 'Deleted “${board.name}”');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, describeError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<BoardsNotifier>();
    // the join: wishes per board, computed in the model (Board.countWishes)
    final wishes = context.watch<WishlistNotifier>().visible;
    final counts = Board.countWishes(wishes);
    final previews = Board.previews(wishes);
    final boards = model.items;
    return Scaffold(
      appBar: AppBar(title: Text('Boards (${model.count})')),
      body: ListStateView(
        loading: model.loading,
        error: boards.isEmpty ? model.error : null,
        isEmpty: boards.isEmpty,
        onRetry: model.loading ? null : model.load,
        empty: EmptyView(
          icon: Icons.dashboard_customize_outlined,
          message: 'No boards yet.\nGroup your wishes: Birthday, Dorm, Gifts…',
          actionLabel: 'Create a board',
          onAction: _edit,
        ),
        child: RefreshIndicator(
          onRefresh: model.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              for (final b in boards)
                BoardTile(
                  board: b,
                  wishCount: counts[b.id] ?? 0,
                  previews: previews[b.id] ?? const [],
                  deleting: model.isDeleting(b.id),
                  onOpen: () => Navigator.pushNamed(context, Routes.boardDetail,
                      arguments: b),
                  onEdit: () => _edit(b),
                  onDelete: () => _delete(b),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _edit,
        icon: const Icon(Icons.add),
        label: const Text('New board'),
      ),
    );
  }
}
