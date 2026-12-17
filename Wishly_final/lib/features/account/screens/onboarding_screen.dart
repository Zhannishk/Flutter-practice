import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/routes.dart';
import '../state/auth_notifier.dart';
import '../state/settings_notifier.dart';
import '../widgets/onboarding_page.dart';

/// F2: the first-launch path. Three slides that explain the app to someone
/// who has never seen it; shown once — the flag lives in shared_preferences.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const pages = [
    OnboardingPage(
      icon: Icons.storefront_outlined,
      title: 'Browse products',
      text: 'Search the catalogue, filter by category, compare up to three '
          'products side by side.',
    ),
    OnboardingPage(
      icon: Icons.favorite_border,
      title: 'Save what you want',
      text: 'Add a product to your wishlist with the price you are ready to '
          'pay and a date to buy before. Group wishes into boards.',
    ),
    OnboardingPage(
      icon: Icons.local_offer_outlined,
      title: 'Buy at the right price',
      text: 'Deals shows which wishes already reached your target price.',
    ),
  ];

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pager = PageController();
  int _page = 0;

  bool get _last => _page == OnboardingScreen.pages.length - 1;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final signedIn = context.read<AuthNotifier>().signedIn;
    await context.read<SettingsNotifier>().setOnboardingDone(true);
    if (!mounted) return;
    unawaited(Navigator.pushReplacementNamed(
        context, signedIn ? Routes.catalogue : Routes.login));
  }

  void _next() => _pager.nextPage(
      duration: const Duration(milliseconds: 300), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(actions: [
        if (!_last) TextButton(onPressed: _finish, child: const Text('Skip')),
      ]),
      body: Column(children: [
        Expanded(
          child: PageView(
            controller: _pager,
            onPageChanged: (i) => setState(() => _page = i),
            children: OnboardingScreen.pages,
          ),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < OnboardingScreen.pages.length; i++)
            Container(
              margin: const EdgeInsets.all(4),
              width: i == _page ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == _page ? scheme.primary : scheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ]),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _last ? _finish : _next,
                child: Text(_last ? 'Get started' : 'Next'),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
