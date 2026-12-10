import 'dart:async';

import 'package:flutter/material.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/models/trip.dart';
import 'package:travel_planner/shared/errors/describe_error.dart';

/// Saves a trip and returns the server's copy. Create or update, decided by the caller.
typedef SaveTrip = Future<Trip> Function(Trip trip);

/// A blank trip for the form: today, one week, no budget.
Trip newTripDraft({String country = ''}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return Trip(
    country: country,
    startDate: today,
    endDate: today.add(const Duration(days: 7)),
    budget: 0,
    rating: 3,
  );
}

String _formatDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// Create and edit in one screen. Pops with the saved trip, or with nothing.
class TripFormScreen extends StatefulWidget {
  const TripFormScreen({
    super.key,
    required this.title,
    required this.initial,
    required this.onSave,
  });

  final String title;
  final Trip initial;
  final SaveTrip onSave;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _country = TextEditingController(text: widget.initial.country);
  late final _budget = TextEditingController(text: widget.initial.budget.toStringAsFixed(0));
  late final _notes = TextEditingController(text: widget.initial.notes);
  late final _startCtl = TextEditingController(text: _formatDate(widget.initial.startDate));
  late final _endCtl = TextEditingController(text: _formatDate(widget.initial.endDate));
  late DateTime _start = widget.initial.startDate;
  late DateTime _end = widget.initial.endDate;
  late int _rating = widget.initial.rating;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _country.dispose();
    _budget.dispose();
    _notes.dispose();
    _startCtl.dispose();
    _endCtl.dispose();
    super.dispose();
  }

  bool get _isDirty =>
      _country.text.trim() != widget.initial.country ||
      _budget.text.trim() != widget.initial.budget.toStringAsFixed(0) ||
      _notes.text.trim() != widget.initial.notes ||
      _formatDate(_start) != _formatDate(widget.initial.startDate) ||
      _formatDate(_end) != _formatDate(widget.initial.endDate) ||
      _rating != widget.initial.rating;

  Future<void> _pickDate({required bool start}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: start ? _start : _end,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (start) {
        _start = picked;
        _startCtl.text = _formatDate(picked);
      } else {
        _end = picked;
        _endCtl.text = _formatDate(picked);
      }
    });
  }

  Future<bool> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your edits to this trip have not been saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() != true || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final trip = widget.initial.copyWith(
      country: _country.text.trim(),
      startDate: _start,
      endDate: _end,
      budget: double.tryParse(_budget.text.trim()) ?? 0,
      rating: _rating,
      notes: _notes.text.trim(),
    );

    try {
      final saved = await widget.onSave(trip);
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = describeError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _country,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Country'),
                onChanged: (_) => setState(() {}),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                validator: (value) => (value ?? '').trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _startCtl,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Start date',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () => unawaited(_pickDate(start: true)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _endCtl,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'End date',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () => unawaited(_pickDate(start: false)),
                validator: (_) =>
                    _end.isBefore(_start) ? 'End must be on or after the start' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _budget,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Budget (USD)'),
                onChanged: (_) => setState(() {}),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                validator: (value) {
                  final amount = double.tryParse((value ?? '').trim());
                  if (amount == null) return 'Enter a number';
                  return amount < 0 ? 'Cannot be negative' : null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _rating,
                decoration: const InputDecoration(labelText: 'Rating'),
                items: [
                  for (var stars = 1; stars <= 5; stars++)
                    DropdownMenuItem<int>(value: stars, child: Text('$stars ★')),
                ],
                onChanged: (value) => setState(() => _rating = value ?? _rating),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Notes'),
                onChanged: (_) => setState(() {}),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
