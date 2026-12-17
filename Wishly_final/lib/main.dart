import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/account/data/auth_repository.dart';
import 'features/account/data/fake_auth_repository.dart';
import 'features/account/data/http_auth_repository.dart';
import 'features/account/state/auth_notifier.dart';
import 'features/account/state/settings_notifier.dart';
import 'features/boards/data/board_repository.dart';
import 'features/boards/data/fake_board_repository.dart';
import 'features/boards/data/http_board_repository.dart';
import 'features/boards/state/boards_notifier.dart';
import 'features/catalogue/data/fake_product_repository.dart';
import 'features/catalogue/data/http_product_repository.dart';
import 'features/catalogue/data/product_cache.dart';
import 'features/catalogue/data/product_repository.dart';
import 'features/catalogue/state/catalogue_notifier.dart';
import 'features/compare/data/compare_repository.dart';
import 'features/compare/data/fake_compare_repository.dart';
import 'features/compare/data/file_compare_repository.dart';
import 'features/compare/state/compare_notifier.dart';
import 'features/deals/data/joined_deals_repository.dart';
import 'features/deals/state/deals_notifier.dart';
import 'features/wishlist/data/fake_wish_repository.dart';
import 'features/wishlist/data/http_wish_repository.dart';
import 'features/wishlist/data/wish_repository.dart';
import 'features/wishlist/state/wishlist_notifier.dart';

/// R19: the composition root — the ONLY file that names Http… / Fake…
/// classes. Read top-down: storage → ApiClient → repositories → notifiers → App.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ---- storage (R20: settings read BEFORE runApp → no theme flash)
  final settings = await SettingsNotifier.load(SharedPreferencesAsync());
  final store = SecureStore();
  final signedIn = await store.readToken() != null;

  // ---- data layer: USE_FAKES=true → no network at all (F11, the exam machine)
  final ProductRepository products;
  final WishRepository wishes;
  final BoardRepository boards;
  final AuthRepository auth;
  final CompareRepository compare;
  final apis = <ApiClient>[];
  if (Env.useFakes) {
    const delay = Duration(milliseconds: 400);
    products = FakeProductRepository(delay: delay);
    wishes = FakeWishRepository(delay: delay);
    boards = FakeBoardRepository(delay: delay);
    auth = FakeAuthRepository(store, delay: const Duration(milliseconds: 600));
    compare = FakeCompareRepository();
  } else {
    // one ApiClient per host; both add the Bearer token from secure storage
    final catalogueApi = ApiClient(null, host: Env.catalogueHost, store: store);
    final mockApi = ApiClient(null, host: Env.host, store: store);
    apis.addAll([catalogueApi, mockApi]);
    products = HttpProductRepository(catalogueApi, FileProductCache());
    wishes = HttpWishRepository(mockApi, basePath: Env.mockPath);
    boards = HttpBoardRepository(mockApi, basePath: Env.mockPath);
    auth = HttpAuthRepository(catalogueApi);
    compare = FileCompareRepository();
  }

  // ---- F3: any 401 from any host → the session is over → AuthGate → login
  final authNotifier = AuthNotifier(auth, signedIn: signedIn);
  for (final api in apis) {
    api.onUnauthorized = () => unawaited(authNotifier.sessionExpired());
  }

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider.value(value: authNotifier),
      ChangeNotifierProvider(
          create: (_) =>
              CatalogueNotifier(products, category: settings.defaultCategory)),
      ChangeNotifierProvider(create: (_) => WishlistNotifier(wishes)),
      ChangeNotifierProvider(create: (_) => BoardsNotifier(boards)),
      // F5: Deals joins the two resources through their own repositories
      ChangeNotifierProvider(
          create: (_) =>
              DealsNotifier(JoinedDealsRepository(wishes, products))),
      ChangeNotifierProvider(create: (_) => CompareNotifier(compare)..load()),
    ],
    child: App(signedIn: signedIn, onboardingDone: settings.onboardingDone),
  ));
}
