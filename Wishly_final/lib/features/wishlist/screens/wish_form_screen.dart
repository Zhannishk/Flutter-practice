import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/busy_button.dart';
import '../../../core/ui/describe_error.dart';
import '../../../core/ui/show_message.dart';
import '../../boards/models/board.dart';
import '../../boards/state/boards_notifier.dart';
import '../../compare/widgets/compare_toggle_button.dart';
import '../models/priority.dart';
import '../models/wish.dart';
import '../models/wish_validators.dart';
import '../state/wishlist_notifier.dart';
import 'wish_form_args.dart';

/// Screen 5 — create AND edit, one screen (R24, R25).
/// Returns the saved Wish through Navigator.pop(context, saved).
class WishFormScreen extends StatefulWidget {
  const WishFormScreen({super.key, required this.args});

  final WishFormArgs args;

  @override
  State<WishFormScreen> createState() => _WishFormScreenState();
}

class _WishFormScreenState extends State<WishFormScreen> {
  final _form = GlobalKey<FormState>();

  // R24: controllers live in State and are disposed.
  late final _title = TextEditingController(text: _wish.title);
  late final _price = TextEditingController(text: _money(_wish.price));
  late final _target = TextEditingController(
      text: widget.args.isNew ? '' : _money(_wish.targetPrice));
  late final _note = TextEditingController(text: _wish.note ?? '');
  late final _deadlineText = TextEditingController(text: _date(_wish.deadline));

  late Priority _priority = _wish.priority;
  late DateTime _deadline = _wish.deadline;
  late bool _bought = _wish.bought;

  /// Final: the board this wish is filed under (null = none).
  late String? _boardId = _wish.boardId;

  @override
  void initState() {
    super.initState();
    // the Board dropdown needs the boards; load them once if not yet there
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final boards = context.read<BoardsNotifier>();
      if (boards.count == 0) unawaited(boards.load());
    });
  }

  /// Something was changed since the screen opened → leaving asks (R25).
  bool _dirty = false;

  Wish get _wish => widget.args.wish;

  static String _money(double v) => v.toStringAsFixed(2);
  static String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    _target.dispose();
    _note.dispose();
    _deadlineText.dispose();
    super.dispose();
  }

  /// R24: tapping outside a field hides the keyboard.
  void _unfocus(PointerDownEvent _) => FocusScope.of(context).unfocus();

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: _deadline.isBefore(today) ? _deadline : today,
      lastDate: DateTime(today.year + 5),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _deadline = picked;
      _deadlineText.text = _date(picked);
      _dirty = true;
    });
  }

  Future<bool> _confirmDiscard() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('What you typed will be lost.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Keep editing')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Discard')),
        ],
      ),
    );
    return leave ?? false;
  }

  Future<void> _save() async {
    if (_form.currentState?.validate() != true) return;
    final note = _note.text.trim();
    final edited = Wish(
      id: _wish.id,
      productId: _wish.productId,
      title: _title.text.trim(),
      price: WishValidators.parseMoney(_price.text) ?? _wish.price,
      targetPrice: WishValidators.parseMoney(_target.text) ?? _wish.price,
      priority: _priority,
      deadline: _deadline,
      bought: _bought,
      note: note.isEmpty ? null : note,
      thumbnail: _wish.thumbnail,
      boardId: _boardId,
    );
    final notifier = context.read<WishlistNotifier>();
    try {
      final saved = widget.args.isNew
          ? await notifier.create(edited)
          : await notifier.update(edited);
      if (!mounted) return;
      // Navigator.pop is not stopped by PopScope → Save never asks.
      Navigator.pop(context, saved);
    } on NotFoundException {
      // F10: deleted on the server meanwhile → say so and leave the form
      if (!mounted) return;
      showMessage(context, "It's gone — this wish was deleted on the server.");
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, describeError(e));
    }
  }

  List<Widget> _fields(List<Board> boards) => [
        TextFormField(
          controller: _title,
          decoration: const InputDecoration(labelText: 'Title'),
          textInputAction: TextInputAction.next,
          validator: WishValidators.title,
          onTapOutside: _unfocus,
        ),
        TextFormField(
          controller: _price,
          decoration: const InputDecoration(
              labelText: 'Current price', prefixText: '\$'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          validator: WishValidators.price,
          onTapOutside: _unfocus,
        ),
        TextFormField(
          controller: _target,
          decoration: const InputDecoration(
              labelText: 'Target price',
              prefixText: '\$',
              helperText: 'The price you are ready to pay'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          validator: (v) => WishValidators.targetPrice(v, _price.text),
          onTapOutside: _unfocus,
        ),
        DropdownButtonFormField<Priority>(
          initialValue: _priority,
          decoration: const InputDecoration(labelText: 'Priority'),
          items: [
            for (final p in Priority.values)
              DropdownMenuItem(value: p, child: Text(p.label)),
          ],
          onChanged: (p) => setState(() => _priority = p ?? _priority),
        ),
        // a wish whose board was deleted shows "No board" (value must exist)
        DropdownButtonFormField<String?>(
          // recreated when the boards arrive, so the current board shows
          key: ValueKey(boards.length),
          initialValue: boards.any((b) => b.id == _boardId) ? _boardId : null,
          decoration: const InputDecoration(labelText: 'Board'),
          items: [
            const DropdownMenuItem<String?>(
                value: null, child: Text('No board')),
            for (final b in boards)
              DropdownMenuItem<String?>(value: b.id, child: Text(b.label)),
          ],
          onChanged: (id) => setState(() => _boardId = id),
        ),
        TextFormField(
          controller: _deadlineText,
          readOnly: true,
          onTap: _pickDate,
          decoration: const InputDecoration(
              labelText: 'Buy before', suffixIcon: Icon(Icons.calendar_today)),
          validator: (_) => WishValidators.deadline(_deadline, DateTime.now(),
              isNew: widget.args.isNew),
        ),
        TextFormField(
          controller: _note,
          decoration: const InputDecoration(labelText: 'Note (optional)'),
          maxLines: 3,
          minLines: 1,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => FocusScope.of(context).unfocus(),
          onTapOutside: _unfocus,
        ),
        if (!widget.args.isNew)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Bought'),
            value: _bought,
            onChanged: (v) => setState(() {
              _bought = v;
              _dirty = true;
            }),
          ),
      ];

  @override
  Widget build(BuildContext context) {
    final saving = context.select<WishlistNotifier, bool>((w) => w.saving);
    final boards = context.watch<BoardsNotifier>().items;
    return PopScope<Wish>(
      // a clean form leaves freely; a dirty one asks first
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final leave = await _confirmDiscard();
        if (leave && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.args.isNew ? 'Add to wishlist' : 'Edit wish'),
          actions: [
            // an existing wish → its product can go to the comparison too
            if (!widget.args.isNew)
              CompareToggleButton(productId: _wish.productId),
          ],
        ),
        body: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _markDirty,
          // Column (not a lazy ListView): every field exists, so
          // validate() checks all of them even when scrolled off screen.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(children: _fields(boards)),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: BusyButton(
              busy: saving,
              onPressed: _save,
              label: widget.args.isNew ? 'Add' : 'Save',
            ),
          ),
        ),
      ),
    );
  }
}
