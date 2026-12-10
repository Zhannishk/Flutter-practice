import 'dart:async';

import 'package:flutter/material.dart';
import 'package:travel_planner/features/catalogue/models/country.dart';
import 'package:travel_planner/features/catalogue/repositories/country_repository.dart';
import 'package:travel_planner/features/catalogue/screens/country_detail_screen.dart';
import 'package:travel_planner/features/catalogue/state/catalogue_notifier.dart';
import 'package:travel_planner/features/trips/state/trips_notifier.dart';
import 'package:travel_planner/shared/widgets/list_state_view.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({
    super.key,
    required this.repository,
    required this.trips,
    required this.onSignOut,
  });

  final CountryRepository repository;
  final TripsNotifier trips;
  final Future<void> Function() onSignOut;

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  late final CatalogueNotifier _catalogue = CatalogueNotifier(widget.repository);
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(_catalogue.load(''));
  }

  @override
  void dispose() {
    _search.dispose();
    _catalogue.dispose();
    super.dispose();
  }

  void _run(String query) => unawaited(_catalogue.load(query));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogue'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () => unawaited(widget.onSignOut()),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search countries',
                border: OutlineInputBorder(),
              ),
              onSubmitted: _run,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _catalogue,
              builder: (context, _) => RefreshIndicator(
                onRefresh: () => _catalogue.load(_search.text),
                child: ListStateView<Country>(
                  state: _catalogue.state,
                  onRetry: () => _run(_search.text),
                  emptyMessage: 'No country matches that search.',
                  loadedBuilder: (context, items) => ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) =>
                        _CountryTile(country: items[index], trips: widget.trips),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountryTile extends StatelessWidget {
  const _CountryTile({required this.country, required this.trips});

  final Country country;
  final TripsNotifier trips;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Image.network(
        country.flag.pngUrl,
        width: 40,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.flag_outlined),
      ),
      title: Text(country.name),
      subtitle: Text(
        '${country.capital ?? 'no capital'} · ${country.region} · ${country.populationLabel}',
      ),
      onTap: () => unawaited(
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CountryDetailScreen(country: country, trips: trips),
          ),
        ),
      ),
    );
  }
}
