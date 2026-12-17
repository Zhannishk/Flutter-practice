import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/routes.dart';
import '../state/auth_notifier.dart';

/// F3: the auth gate. Sits above every screen (MaterialApp.builder) and
/// listens to AuthNotifier. The moment signedIn turns false — sign out in
/// Settings OR a 401 from any request — it clears user data
/// ([onSignedOut]) and replaces the whole stack with the login screen.
/// Screens never navigate to login themselves.
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.navigatorKey,
    required this.onSignedOut,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final VoidCallback onSignedOut;
  final Widget child;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthNotifier _auth;
  late bool _wasSignedIn;

  @override
  void initState() {
    super.initState();
    _auth = context.read<AuthNotifier>();
    _wasSignedIn = _auth.signedIn;
    _auth.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    final now = _auth.signedIn;
    if (_wasSignedIn && !now) {
      widget.onSignedOut();
      widget.navigatorKey.currentState
          ?.pushNamedAndRemoveUntil(Routes.login, (_) => false);
    }
    _wasSignedIn = now;
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
