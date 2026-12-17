import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/busy_button.dart';
import '../../../core/ui/describe_error.dart';
import '../models/board.dart';
import '../state/boards_notifier.dart';
import 'emoji_picker.dart';

/// Create or rename a board. The dialog saves by itself (button disabled
/// while in flight) and closes with the board the SERVER returned.
class BoardFormDialog extends StatefulWidget {
  const BoardFormDialog({super.key, this.board});

  /// null → a new board; otherwise the board being edited.
  final Board? board;

  @override
  State<BoardFormDialog> createState() => _BoardFormDialogState();
}

class _BoardFormDialogState extends State<BoardFormDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.board?.name ?? '');
  late final _description =
      TextEditingController(text: widget.board?.description ?? '');
  late String _emoji = widget.board?.emoji ?? Board.defaultEmoji;
  ApiException? _error;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Enter a name';
    if (name.length > 30) return 'At most 30 characters';
    final taken = context
        .read<BoardsNotifier>()
        .nameTaken(name, exceptId: widget.board?.id);
    return taken ? 'You already have a board with this name' : null;
  }

  Future<void> _save() async {
    if (_form.currentState?.validate() != true) return;
    final notifier = context.read<BoardsNotifier>();
    final text = _description.text.trim();
    final old = widget.board;
    setState(() => _error = null);
    try {
      final saved = old == null
          ? await notifier.create(Board.draft(
              name: _name.text.trim(),
              emoji: _emoji,
              now: DateTime.now(),
              description: text.isEmpty ? null : text))
          : await notifier.update(Board(
              id: old.id,
              name: _name.text.trim(),
              emoji: _emoji,
              createdAt: old.createdAt,
              description: text.isEmpty ? null : text));
      if (mounted) Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.select<BoardsNotifier, bool>((b) => b.saving);
    final error = _error;
    return AlertDialog(
      title: Text(widget.board == null ? 'New board' : 'Edit board'),
      content: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Name'),
              textInputAction: TextInputAction.next,
              validator: _validateName,
            ),
            EmojiPicker(
              selected: _emoji,
              onSelected: (e) => setState(() => _emoji = e),
            ),
            TextFormField(
              controller: _description,
              decoration:
                  const InputDecoration(labelText: 'Description (optional)'),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(describeError(error),
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        BusyButton(busy: saving, onPressed: _save, label: 'Save'),
      ],
    );
  }
}
