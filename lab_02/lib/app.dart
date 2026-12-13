import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/ui/routes.dart';
import 'features/account/screens/about_screen.dart';
import 'features/account/screens/login_screen.dart';
import 'features/account/screens/settings_screen.dart';
import 'features/account/state/settings_notifier.dart';
import 'features/catalogue/models/product.dart';
import 'features/catalogue/screens/catalogue_screen.dart';
import 'features/catalogue/screens/product_detail_screen.dart';
import 'features/wishlist/models/wish.dart';
import 'features/wishlist/screens/wish_form_args.dart';
import 'features/wishlist/screens/wish_form_screen.dart';
import 'features/wishlist/screens/wishlist_screen.dart';

/// Seven screens behind one MaterialApp.
class App extends StatelessWidget {
  const App({super.key, required this.signedIn});

  /// Read from secure storage in main(): R28 — the first screen depends
  /// on the stored token (login vs. catalogue).
  final bool signedIn;

  static const _seed = Color(0xFFC2185B);

  /// R28: named routes, constants from Routes. Arguments are typed here.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    return switch (settings.name) {
      Routes.catalogue => _page(settings, const CatalogueScreen()),
      Routes.product when args is Product =>
        _page(settings, ProductDetailScreen(product: args)),
      Routes.wishlist => _page(settings, const WishlistScreen()),
      // The form returns a Wish → the route must be MaterialPageRoute<Wish>,
      // otherwise pushNamed<Wish> fails its cast.
      Routes.wishForm when args is WishFormArgs => MaterialPageRoute<Wish>(
          settings: settings, builder: (_) => WishFormScreen(args: args)),
      Routes.settings => _page(settings, const SettingsScreen()),
      Routes.about => _page(settings, const AboutScreen()),
      _ => _page(settings, const LoginScreen()),
    };
  }

  static MaterialPageRoute<void> _page(RouteSettings settings, Widget screen) =>
      MaterialPageRoute<void>(settings: settings, builder: (_) => screen);

  @override
  Widget build(BuildContext context) {
    // select: the whole app rebuilds only when the theme flag flips
    final dark = context.select<SettingsNotifier, bool>((s) => s.dark);
    return MaterialApp(
      title: 'Wishly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: _seed),
      darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: _seed,
          brightness: Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: signedIn ? Routes.catalogue : Routes.login,
      // exactly ONE initial route (the default would also push '/')
      onGenerateInitialRoutes: (name) =>
          [onGenerateRoute(RouteSettings(name: name))],
      onGenerateRoute: onGenerateRoute,
    );
  }
}
