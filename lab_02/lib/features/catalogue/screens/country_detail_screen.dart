import 'dart:async';

import 'package:flutter/material.dart';
import 'package:travel_planner/features/catalogue/models/country.dart';
import 'package:travel_planner/features/trips/models/trip.dart';
import 'package:travel_planner/features/trips/screens/trip_form_screen.dart';
import 'package:travel_planner/features/trips/state/trips_notifier.dart';
import 'package:url_launcher/url_launcher.dart';

class CountryDetailScreen extends StatelessWidget {
  const CountryDetailScreen({super.key, required this.country, required this.trips});

  final Country country;
  final TripsNotifier trips;

  Future<void> _openFlag(BuildContext context) async {
    final opened = await launchUrl(
      Uri.parse(country.flag.pngUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the link')),
      );
    }
  }

  Future<void> _addTrip(BuildContext context) async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute<Trip>(
        builder: (_) => TripFormScreen(
          title: 'New trip',
          initial: newTripDraft(country: country.name),
          onSave: trips.create,
        ),
      ),
    );
    if (saved != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip saved')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(country.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Image.network(
            country.flag.pngUrl,
            height: 120,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.flag_outlined, size: 64),
          ),
          const SizedBox(height: 12),
          Text(country.officialName, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Capital: ${country.capital ?? 'none listed'}'),
          Text('Region: ${country.region}'),
          Text('Population: ${country.populationLabel}'),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open flag'),
            onPressed: () => unawaited(_openFlag(context)),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add to my trips'),
            onPressed: () => unawaited(_addTrip(context)),
          ),
        ],
      ),
    );
  }
}
