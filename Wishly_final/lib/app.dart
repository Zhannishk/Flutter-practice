import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/ui/routes.dart';
import 'features/account/screens/about_screen.dart';
import 'features/account/screens/login_screen.dart';
import 'features/account/screens/onboarding_screen.dart';
import 'features/account/screens/settings_screen.dart';
import 'features/account/state/settings_notifier.dart';
import 'features/account/widgets/auth_gate.dart';
import 'features/boards/models/board.dart';
import 'features/boards/screens/board_detail_screen.dart';
import 'features/boards/screens/boards_screen.dart';
import 'features/boards/state/boards_notifier.dart';
import 'features/catalogue/models/product.dart';
import 'features/catalogue/screens/catalogue_screen.dart';
import 'features/catalogue/screens/product_detail_screen.dart';
import 'features/compare/screens/compare_screen.dart';
import 'features/deals/screens/deals_screen.dart';
import 'features/wishlist/models/wish.dart';
import 'features/wishlist/screens/wish_form_args.dart';
import 'features/wishlist/screens/wish_form_screen.dart';
import 'features/wishlist/screens/wishlist_screen.dart';
import 'features/wishlist/state/wishlist_notifier.dart';

/// Twelve screens behind one MaterialApp.
class App extends StatelessWidget {
  const App({super.key, required this.signedIn, required this.onboardingDone});

  /// Read in main(): the first screen depends on them (R28, F2).
  final bool signedIn;
  final bool onboardingDone;

  /// Lets the AuthGate navigate from outside any screen (F3).
  static final navigatorKey = GlobalKey<NavigatorState>();

  static const _seed = Color(0xFFC2185B);

  /// F2 + R28: onboarding once → login → catalogue.
  String get _firstRoute => !onboardingDone
      ? Routes.onboarding
      : signedIn
          ? Routes.catalogue
          : Routes.login;

  /// R28: named routes, constants from Routes. Arguments are typed here.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    return switch (settings.name) {
      Routes.onboarding => _page(settings, const OnboardingScreen()),
      Routes.catalogue => _page(settings, const CatalogueScreen()),
      Routes.product when args is Product =>
        _page(settings, ProductDetailScreen(product: args)),
      Routes.compare => _page(settings, const CompareScreen()),
      Routes.wishlist => _page(settings, const WishlistScreen()),
      // The form returns a Wish → the route must be MaterialPageRoute<Wish>,
      // otherwise pushNamed<Wish> fails its cast.
      Routes.wishForm when args is WishFormArgs => MaterialPageRoute<Wish>(
          settings: settings, builder: (_) => WishFormScreen(args: args)),
      Routes.deals => _page(settings, const DealsScreen()),
      Routes.boards => _page(settings, const BoardsScreen()),
      Routes.boardDetail when args is Board =>
        _page(settings, BoardDetailScreen(board: args)),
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
      navigatorKey: navigatorKey,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: _seed),
      darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: _seed,
          brightness: Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      // F3: every screen sits under the auth gate
      builder: (context, child) => AuthGate(
        navigatorKey: navigatorKey,
        onSignedOut: () {
          context.read<WishlistNotifier>().reset();
          context.read<BoardsNotifier>().reset();
        },
        child: child ?? const SizedBox.shrink(),
      ),
      initialRoute: _firstRoute,
      // exactly ONE initial route (the default would also push '/')
      onGenerateInitialRoutes: (name) =>
          [onGenerateRoute(RouteSettings(name: name))],
      onGenerateRoute: onGenerateRoute,
    );
  }
}
