import 'dart:async';

import 'package:flutter/material.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/models/trip.dart';
import 'package:travel_planner/features/trips/screens/trip_form_screen.dart';
import 'package:travel_planner/features/trips/state/trips_notifier.dart';
import 'package:travel_planner/shared/errors/describe_error.dart';
import 'package:travel_planner/shared/widgets/list_state_view.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key, required this.trips});

  final TripsNotifier trips;

  Future<void> _openForm(BuildContext context, Trip? existing) async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute<Trip>(
        builder: (_) => TripFormScreen(
          title: existing == null ? 'New trip' : 'Edit trip',
          initial: existing ?? newTripDraft(),
          onSave: existing == null ? trips.create : trips.update,
        ),
      ),
    );
    if (saved != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip saved')),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, Trip trip) async {
    final id = trip.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete the ${trip.country} trip?'),
        content: const Text('It will be removed from the server.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await trips.delete(id);
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeError(e))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('New trip'),
        onPressed: () => unawaited(_openForm(context, null)),
      ),
      body: ListenableBuilder(
        listenable: trips,
        builder: (context, _) => RefreshIndicator(
          onRefresh: trips.load,
          child: ListStateView<Trip>(
            state: trips.state,
            onRetry: () => unawaited(trips.load()),
            emptyMessage: 'No trips yet. Add one from the catalogue or with the button below.',
            loadedBuilder: (context, items) => ListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final trip = items[index];
                return ListTile(
                  title: Text('${trip.country} · ${trip.nights} nights'),
                  subtitle: Text('${trip.rating} ★ · budget ${trip.budget.toStringAsFixed(0)}'),
                  onTap: () => unawaited(_openForm(context, trip)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Delete',
                    onPressed: () => unawaited(_confirmDelete(context, trip)),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
