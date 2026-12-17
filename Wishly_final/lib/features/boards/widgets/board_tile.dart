import 'package:flutter/material.dart';

import '../../catalogue/widgets/product_thumb.dart';
import '../models/board.dart';

/// One board: its emoji, name, how many wishes it holds, and a menu.
class BoardTile extends StatelessWidget {
  const BoardTile({
    super.key,
    required this.board,
    required this.wishCount,
    this.previews = const [],
    required this.deleting,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final Board board;
  final int wishCount;

  /// Up to three product pictures of the wishes on this board.
  final List<String> previews;
  final bool deleting;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final description = board.description;
    return ListTile(
      onTap: onOpen,
      leading: Text(board.emoji, style: const TextStyle(fontSize: 28)),
      title: Text(board.name),
      isThreeLine: previews.isNotEmpty,
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text([
          wishCount == 1 ? '1 wish' : '$wishCount wishes',
          if (description != null) description,
        ].join(' · ')),
        if (previews.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(children: [
            for (final url in previews)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: ProductThumb(url: url, size: 32),
                ),
              ),
          ]),
        ],
      ]),
      trailing: deleting
          ? const SizedBox.square(
              dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit();
                } else {
                  onDelete();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
    );
  }
}
