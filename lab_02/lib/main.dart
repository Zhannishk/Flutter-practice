import 'package:flutter/widgets.dart';
import 'package:travel_planner/app.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/env.dart';
import 'package:travel_planner/core/storage/in_memory_token_store.dart';
import 'package:travel_planner/core/storage/secure_token_store.dart';
import 'package:travel_planner/core/storage/token_store.dart';
import 'package:travel_planner/features/auth/auth_repository.dart';
import 'package:travel_planner/features/auth/fake_auth_repository.dart';
import 'package:travel_planner/features/catalogue/repositories/country_repository.dart';
import 'package:travel_planner/features/catalogue/repositories/fake_country_repository.dart';
import 'package:travel_planner/features/catalogue/repositories/http_country_repository.dart';
import 'package:travel_planner/features/trips/repositories/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/repositories/http_trip_repository.dart';
import 'package:travel_planner/features/trips/repositories/trip_repository.dart';

/// The composition root (R19): the only file that chooses real or fake implementations.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Env.useFakes && Env.collectionHost.isEmpty) {
    throw StateError(
      'COLLECTION_HOST is empty. Run with --dart-define-from-file=env/dev.json or USE_FAKES=true.',
    );
  }

  final TokenStore tokens = Env.useFakes ? InMemoryTokenStore() : SecureTokenStore();
  final AuthRepository auth = FakeAuthRepository(tokens); // real sign-in route not wired yet
  final CountryRepository countries = Env.useFakes
      ? FakeCountryRepository()
      : HttpCountryRepository(ApiClient(host: Env.catalogueHost, tokens: tokens));
  final TripRepository trips = Env.useFakes
      ? FakeTripRepository()
      : HttpTripRepository(ApiClient(host: Env.collectionHost, tokens: tokens));
  final bool signedIn = (await tokens.read()) != null;

  runApp(
    TravelPlannerApp(
      initiallySignedIn: signedIn,
      auth: auth,
      countries: countries,
      tripRepository: trips,
    ),
  );
}
