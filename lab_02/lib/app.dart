import 'dart:async';

import 'package:flutter/material.dart';
import 'package:travel_planner/features/auth/auth_repository.dart';
import 'package:travel_planner/features/auth/login_screen.dart';
import 'package:travel_planner/features/catalogue/repositories/country_repository.dart';
import 'package:travel_planner/features/catalogue/screens/catalogue_screen.dart';
import 'package:travel_planner/features/trips/repositories/trip_repository.dart';
import 'package:travel_planner/features/trips/screens/trips_screen.dart';
import 'package:travel_planner/features/trips/state/trips_notifier.dart';

class TravelPlannerApp extends StatefulWidget {
  const TravelPlannerApp({
    super.key,
    required this.initiallySignedIn,
    required this.auth,
    required this.countries,
    required this.tripRepository,
  });

  final bool initiallySignedIn;
  final AuthRepository auth;
  final CountryRepository countries;
  final TripRepository tripRepository;

  @override
  State<TravelPlannerApp> createState() => _TravelPlannerAppState();
}

class _TravelPlannerAppState extends State<TravelPlannerApp> {
  late bool _signedIn = widget.initiallySignedIn;
  late final TripsNotifier _trips = TripsNotifier(widget.tripRepository);

  @override
  void dispose() {
    _trips.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    await widget.auth.signOut();
    if (!mounted) return;
    setState(() => _signedIn = false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel planner',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: _signedIn
          ? HomeShell(countries: widget.countries, trips: _trips, onSignOut: _signOut)
          : LoginScreen(
              auth: widget.auth,
              onSignedIn: () => setState(() => _signedIn = true),
            ),
    );
  }
}

/// The two tabs behind the login: the catalogue and the user's own trips.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.countries,
    required this.trips,
    required this.onSignOut,
  });

  final CountryRepository countries;
  final TripsNotifier trips;
  final Future<void> Function() onSignOut;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    unawaited(widget.trips.load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          CatalogueScreen(
            repository: widget.countries,
            trips: widget.trips,
            onSignOut: widget.onSignOut,
          ),
          TripsScreen(trips: widget.trips),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.public), label: 'Catalogue'),
          NavigationDestination(icon: Icon(Icons.flight), label: 'My trips'),
        ],
      ),
    );
  }
}
