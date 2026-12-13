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
import 'features/catalogue/data/fake_product_repository.dart';
import 'features/catalogue/data/http_product_repository.dart';
import 'features/catalogue/data/product_cache.dart';
import 'features/catalogue/data/product_repository.dart';
import 'features/catalogue/state/catalogue_notifier.dart';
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

  // ---- data layer: USE_FAKES=true → no network at all (defence machine)
  final ProductRepository products;
  final WishRepository wishes;
  final AuthRepository auth;
  if (Env.useFakes) {
    products = FakeProductRepository(delay: const Duration(milliseconds: 400));
    wishes = FakeWishRepository(delay: const Duration(milliseconds: 400));
    auth = FakeAuthRepository(store, delay: const Duration(milliseconds: 600));
  } else {
    // one ApiClient per host; both add the Bearer token from secure storage
    final catalogueApi = ApiClient(null, host: Env.catalogueHost, store: store);
    final wishApi = ApiClient(null, host: Env.host, store: store);
    products = HttpProductRepository(catalogueApi, FileProductCache());
    wishes = HttpWishRepository(wishApi, basePath: Env.mockPath);
    auth = HttpAuthRepository(catalogueApi);
  }

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider(
          create: (_) => AuthNotifier(auth, signedIn: signedIn)),
      ChangeNotifierProvider(
          create: (_) => CatalogueNotifier(products,
              category: settings.defaultCategory)),
      ChangeNotifierProvider(create: (_) => WishlistNotifier(wishes)),
    ],
    child: App(signedIn: signedIn),
  ));
}
